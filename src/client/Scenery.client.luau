local surface=require(game.ReplicatedStorage.BeastboundShared.Footing)
local F=require(script.Parent.Facets)
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V=Vector3.new
local root=workspace:WaitForChild("BeastboundScenery")
local folder=Instance.new("Folder",workspace);folder.Name="OakheartVista"
local rng=Random.new(411)
local player=game.Players.LocalPlayer
local garden,dune=F.garden(false),F.garden(true)
local oak,acacia=F.oak(false),F.oak(true)
-- Ridge silhouettes now come from the closed Blender relief tiles.
local balloons={}
local t=F.balloon("2082CC")
for i=1,3 do
 if t then
  for j=0,1 do
   local v=({V(-46,62,-162),V(61,48,-185),V(-115,48,115),V(-410,102,-300),V(540,132,30),V(200,116,460)})[i+j*3]
   local b=F.place(t,folder,v,Vector3.one*(i==1 and 1.4 or 1),i*.35)
   table.insert(balloons,{part=b,base=b.CFrame})
  end
 end
end
-- Overgrowth follows the existing trunks. Their collision remains server-owned.
local seen={}
local function decorate(obj)
 if oak and obj.Name=="Canopy" and obj:IsA("Part") and obj.Shape==Enum.PartType.Ball and obj.Position.Magnitude<110 then
  obj.LocalTransparencyModifier=1
 end
 if obj.Name~="Oak" and obj.Name~="Bark" then return end
 if not obj:IsA("BasePart") or seen[obj] then return end
 seen[obj]=true
 local p=obj.Position
 local zone=A.region(p.X,p.Z)
 if zone==4 or zone==7 or zone~=1 and rng:NextNumber()>.39 then return end
 local dry=zone==5 or zone==6
 local sc=math.clamp(obj.Size.Y/17,.68,1.52)
 seen[obj]=F.place(dry and acacia or oak,folder,V(p.X,surface(p.X,p.Z,p.Y-obj.Size.Y*.5)-.45,p.Z),Vector3.one*sc,rng:NextNumber(0,6.28))
end
root.ChildRemoved:Connect(function(obj)
 local item=seen[obj]
 seen[obj]=nil
 if typeof(item)=="Instance" then item:Destroy() end
end)
root.ChildAdded:Connect(decorate)
for _,obj in root:GetChildren() do decorate(obj) end
local clusters={}
local function patch(x,z,h,scale,dry)
 local item=F.place(dry and dune or garden,folder,V(x,surface(x,z,h)-.15,z),Vector3.one*scale,rng:NextNumber(0,6.28))
 if item then
  item.CastShadow=false;table.insert(clusters,item)
 end
end
for _,d in {-1,1} do
 for _,s in {-1,1} do
  for i,x in {12,16,22,44,55,67} do
   patch(d*(11+i%3*1.55),s*x,0,i==1 and .64 or .94,false)
   if i%2==1 then patch(s*x,d*(11+rng:NextNumber(0,4)),0,.58+i*.077,false) end
  end
 end
end
for i=1,740 do
 local x,z=rng:NextNumber(-710,710),rng:NextNumber(-710,710)
 if i<=180 then x,z=x*.26,z*.26 end
 local h,water,path=A.sample(x,z)
 if path or water<8 or h>75 or math.abs(x)<12 or math.abs(z)<12 or math.max(math.abs(x),math.abs(z))<47 then continue end
 local zone=A.region(x,z)
 if zone==4 or zone==7 or (zone<4 and i%3~=0) then continue end
 patch(x,z,h-.25,rng:NextNumber(.44,1.42),zone==5 or zone==6)
 if i%65==0 then task.wait() end
end
local nextCheck=0
local lastEye,lastRange
game:GetService("RunService").Heartbeat:Connect(function()
 local now=workspace:GetServerTimeNow()
 if now<nextCheck or not workspace.CurrentCamera then return end
 nextCheck=now+.2
 for i,b in ipairs(balloons) do
  b.part.CFrame=b.base+V(math.sin(now*.035+i)*18,math.sin(now*.24+i)*3,math.cos(now*.04+i)*6)
 end
 local eye=workspace.CurrentCamera.CFrame.Position
 local range=player:GetAttribute("ReducedFX") and 84 or 185
 if eye==lastEye and range==lastRange then return end
 lastEye,lastRange=eye,range
 for _,p in clusters do
  local target=(p.Position-eye).Magnitude<range and folder or nil
  if p.Parent~=target then p.Parent=target end
 end
end)

-- Keep one ring of lake scenery loaded. Geometry is shared across all twelve shores.
local lakeFolder=Instance.new("Folder",folder)
lakeFolder.Name="Lakeside"
local activeLake
local function dress(id)
 lakeFolder:ClearAllChildren()
 if not id then return end
 local lake=A.routes[id]
 local seed=Random.new(8209+id)
 local dry=id==11 or id==12 or id==17 or id==18
 local tint=Color3.fromHex(({"ADC9F5","97EAD2","FFBCE2","FFCC66","F28556","AE9AFF","CDEEFF","F7D5FA","6FCFA6","FFBE68","FF885A","A79BE4"})[id-7])
 local light=player:GetAttribute("ReducedFX")
 local started=os.clock()
 for i=1,light and 60 or 180 do
  if i%8==0 and os.clock()-started>.001 then task.wait();started=os.clock() end
  local a=seed:NextNumber(0,6.283)
  local r=seed:NextNumber(142,314)
  local x,z=lake.lakeX+math.cos(a)*r,lake.z+math.sin(a)*r
  local y,w,path=A.sample(x,z)
  if path or w<7 or (math.abs(z-lake.z)<30 and math.abs(x)<990) then continue end
  local tree=i%3==0 or (not dry and i%4==1)
  local source=tree and (dry and acacia or oak) or (dry and dune or garden)
  local size=tree and seed:NextNumber(.87,2.2) or seed:NextNumber(.7,1.7)
  local o=F.place(source,lakeFolder,V(x,surface(x,z,y)-.45,z),V(size,size,size),a)
  if o then o.Color=Color3.new(1,1,1):Lerp(tint,.63);o.CastShadow=tree and not light end
 end
end
-- Seed each patch independently so revisiting a trail restores the same grove.
local patches={}
local function grove(cx,cz,light)
 local pack=Instance.new("Folder",folder);pack.Name="Trail grove"
 local rand=Random.new((cx+23)*101+cz+31)
 for i=1,light and 14 or 32 do
  local x,z=cx*112+rand:NextNumber(0,112),cz*112+rand:NextNumber(0,112)
  if math.abs(x)>1550 or math.abs(z)>1940 or math.max(math.abs(x),math.abs(z))<705 then continue end
  local h,w,path=A.sample(x,z)
  if path or h>121 or w<9 or math.noise(x/115,z/144)<-.23 then continue end
  local clear=true
  for j=8,19 do
   local v=A.routes[j]
   if (x-v.x)^2+(z-v.z)^2<88^2 then clear=false;break end
  end
  if not clear then continue end
  local dry=A.region(x,z)==5
  local tree=i%3==1
  local source=tree and (dry and acacia or oak) or (dry and dune or garden)
  local k=rand:NextNumber(.6,tree and 2.35 or 1.8)
  local ob=F.place(source,pack,V(x,surface(x,z,h)-.4,z),V(k,k*rand:NextNumber(.85,1.55),k),rand:NextNumber(0,6.28))
  if ob then
   ob.CastShadow=tree and not light
   ob.Color=Color3.fromHex(h>74 and "BBD3F8" or i%5==0 and "FFCF89" or "D7FDF1")
  end
 end
 return pack
end
local previousLight,lastX,lastZ
local function stream(pos)
 local light=player:GetAttribute("ReducedFX")
 local x,z=math.floor(pos.X/112),math.floor(pos.Z/112)
 if x==lastX and z==lastZ and previousLight==light then return end
 lastX,lastZ=x,z
 local span=light and 1 or 2
 for key,v in pairs(patches) do
  if previousLight~=light or math.abs(v.x-x)>span or math.abs(v.z-z)>span then v.model:Destroy();patches[key]=nil end
 end
 previousLight=light
 for i=x-span,x+span do
  for j=z-span,z+span do
   local key=i..":"..j
   if not patches[key] then patches[key]={model=grove(i,j,light),x=i,z=j};task.wait() end
  end
 end
end
while task.wait(.6) do
 local rootPart=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local nearest,best=nil,430
 if rootPart then
  for id=8,19 do
   local v=A.routes[id]
   local dist=(rootPart.Position-V(v.lakeX,0,v.z)).Magnitude
   if dist<best then nearest,best=id,dist end
  end
 end
 if rootPart then stream(rootPart.Position) end
 if nearest~=activeLake then activeLake=nearest;dress(nearest) end
end
