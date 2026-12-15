local F=require(script.Parent.Facets)
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V=Vector3.new
local root=workspace:WaitForChild("BeastboundScenery")
local folder=Instance.new("Folder",workspace);folder.Name="OakheartVista"
local rng=Random.new(411)
local player=game.Players.LocalPlayer
local garden,dune=F.garden(false),F.garden(true)
local oak,acacia=F.oak(false),F.oak(true)
local cliff,mesa=F.ridge(false),F.ridge(true)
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
for i=1,48 do
 local angle=i*math.pi/24
 local x,z=math.cos(angle),math.sin(angle)
 local center=V(x,0,z)*895/math.max(math.abs(x),math.abs(z))
 local dry=A.region(center.X,center.Z)
 F.place((dry==5 or dry==6) and mesa or cliff,folder,center,V(145,135+rng:NextNumber(0,135),125),-angle+1.57)
end
local ridges={}
for i,v in ipairs({{-48,-149,92},{49,-146,74},{136,89,63},{-159,90,64},{-526,524,121},{-206,498,86},{582,-81,119},{656,72,94},{394,173,96},{354,-74,68}}) do
 local h=A.sample(v[1],v[2])
 local ridge=F.place(i<5 and cliff or mesa,folder,V(v[1],h-3,v[2]),V(i<5 and 26 or 42,v[3],29),i*.07)
 if ridge then table.insert(ridges,ridge) end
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
 F.place(dry and acacia or oak,folder,p+V(0,obj.Size.Y*.02,0),Vector3.one*sc,rng:NextNumber(0,6.28))
end
root.ChildAdded:Connect(decorate)
for _,obj in root:GetChildren() do decorate(obj) end
local clusters={}
local function patch(x,z,h,scale,dry)
 local item=F.place(dry and dune or garden,folder,V(x,h,z),Vector3.one*scale,rng:NextNumber(0,6.28))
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
game:GetService("RunService").Heartbeat:Connect(function()
 local now=workspace:GetServerTimeNow()
 if now<nextCheck or not workspace.CurrentCamera then return end
 nextCheck=now+.2
 for i,b in ipairs(balloons) do
  b.part.CFrame=b.base+V(math.sin(now*.035+i)*18,math.sin(now*.24+i)*3,math.cos(now*.04+i)*6)
 end
 local eye=workspace.CurrentCamera.CFrame.Position
 local target=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 for _,rock in ridges do
  local function fade(point)
   local q=rock.CFrame:PointToObjectSpace(point)/(rock.Size*.5)
   return math.clamp((1.15-math.max(math.abs(q.X),math.abs(q.Y),math.abs(q.Z)))*4,0,1)
  end
  rock.LocalTransparencyModifier=math.max(fade(eye),target and fade(target.Position) or 0)
 end
 local range=player:GetAttribute("ReducedFX") and 84 or 185
 for _,p in clusters do
  local target=(p.Position-eye).Magnitude<range and folder or nil
  if p.Parent~=target then p.Parent=target end
 end
end)
