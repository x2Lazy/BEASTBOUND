local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V,H,M=Vector3.new,Color3.fromHex,Enum.Material
local K={encounters={}}
function K.build(parent,states,sync,rig)
 local district=Instance.new("Folder",parent);district.Name="Living Kingdom"
 local function part(name,pos,size,color,solid,mat,roll)
  local a=Instance.new("Part")
  a.Name=name;a.Size=size;a.Color=H(color);a.Material=mat or M.WoodPlanks
  a.Anchored=true;a.CanTouch=false;a.CanCollide=solid or false;a.CanQuery=a.CanCollide
  a.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,roll or 0);a.Parent=district
  return a
 end
 local function interact(part,title,verb,fn)
  local pp=Instance.new("ProximityPrompt",part)
  pp.RequiresLineOfSight=false;pp.ObjectText=title;pp.ActionText=verb;pp.KeyboardKeyCode=Enum.KeyCode.R;pp.HoldDuration=.3;pp.MaxActivationDistance=9
  pp.Triggered:Connect(function(p)
   local s=states[p];local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
   if not root or not h or h.Health<=0 or (root.Position-part.Position).Magnitude>11 or not s or not s.ready or s.duel or s.bond then return end
   if os.clock()<(s.buildingCD or 0) then return end
   s.buildingCD=os.clock()+1;fn(p,s)
  end)
 end
 local function sign(part,name)
  local board=Instance.new("BillboardGui",part);board.Size=UDim2.fromOffset(164,27);board.MaxDistance=52
  local t=Instance.new("TextLabel",board);t.Size=UDim2.fromScale(1,1);t.Text=name;t.TextColor3=H("FFDE68")
  t.BackgroundColor3=H("103440");t.Font=Enum.Font.GothamBlack;t.TextSize=14
  Instance.new("UICorner",t);require(game.ReplicatedStorage.BeastboundShared.Filigree).plate(t,H("FFCF78"))
 end
 for i,c in ipairs(A.camps) do
  local base=V(c.x-21,0,c.z+14)
  local name=({"Oakheart Inn","Briar Stables","Moon Shop","Cloudbreak Guild","Ochre Inn","Amber Stables","Cinder Guild"})[i]
  local function at(x,y,z) return base+V(x,y,z) end
  part("Porch",at(0,.1,-1),V(18,.4,17),"946047",true)
  part("Rear",at(0,4,6),V(16,8,.5),"DFA865",true)
  for _,d in {-1,1} do
   part("Wall",at(d*8,4,0),V(.5,8,12),"EAC486",true)
   part("Roof",at(d*4.5,9.4,0),V(10,.83,16),c.tint,true,M.Slate,-d*.36)
   part("Post",at(d*7.7,4,-6),V(.8,8,.8),"48293A",true)
   for j=1,3 do
    part("Trim",at(d*(1+j*2.4),10.9-j*.9,-8),V(2.9,.34,.42),"FFF1B3",false,M.Wood,-d*.36)
   end
   if name:find("Inn") then
    part("Bed",at(d*5,1,2),V(4,1.4,6),"914D4E",true)
    part("Pillow",at(d*5,2,4),V(3,.6,1.5),"FFF2CD")
   elseif name:find("Stables") then
    for j=1,3 do part("Hay bale",at(d*6,1,j*2-2),V(3,2,1.9),"F2BE58",true,M.Grass) end
    part("Rail",at(d*4,2.4,1),V(.4,.4,8),"764331")
   else
    for j=1,3 do
     part("Shelf",at(d*5,1.5*j,4),V(5,.28,2),"65413A")
     for b=1,5 do part("Stock",at(d*(2.9+b*.72),1.5*j+.61,4),V(.52,1,1.3),b%2==0 and c.tint or "A6543F") end
    end
   end
  end
  sign(part("Nameplate",at(0,7.45,-6),V(11,1.5,.6),"55392F"),name)
  local lamp=part("Hearth",at(0,6,0),V(1.3,1.7,1.3),"FFCC71",false,M.Neon)
  local light=Instance.new("PointLight",lamp);light.Color=lamp.Color;light.Range=16
  local desk=part("Counter",at(0,1.4,2),V(4,2.5,2),"714335",true)
  if name:find("Shop") then desk.Name="Produce stall"
  else
   interact(desk,name,name:find("Guild") and "Read contract" or "Rest",function(p,s)
    if name:find("Guild") then sync(p,s,"Stamp your passport at the arch east of "..c.name);return end
    if s.r and (s.r.combatUntil or 0)<workspace:GetServerTimeNow() then s.r.energy=100;sync(p,s,"Your companion is rested.")
    else sync(p,s,"Bring a summoned companion out of combat.") end
   end)
  end
  if i>1 then
   K.encounters[i+119]={zone=i,level=8+(i-2)*7,role="Guardian",species=({"","Bear","Jadehorn","Wyvern","SunLion","Thunderbird","Emberdrake"})[i],pos=V(c.x+23,0,c.z-19)}
  end
 end
 for i,c in ipairs(A.caves) do
  local base=V(c[1],-65,c[2])
  local function chamber(x,y,z) return base+V(x,y,z) end
  local tint=({"5BF4CB","91CBFF","FFBA47"})[i]
  part("Sanctum",chamber(0,-1,0),V(44,2,64),"4D5068",true,M.Slate)
  part("Vault",chamber(0,18,0),V(44,2,64),"383044",true,M.Slate)
  for _,d in {-1,1} do
   part("Wall",chamber(d*22,8,0),V(2,18,64),"514665",true,M.Brick)
   part("Wall",chamber(0,8,d*32),V(44,18,2),"514665",true,M.Brick)
   for j=-2,2 do
    local v=chamber(d*12,0,j*12)
    part("Column",v+V(0,8,0),V(3,17,3),"716980",true,M.Marble)
    for _,y in {1,14,16} do part("Capital",v+V(0,y,0),V(4,1,4),"B1875B") end
    local gem=part("Rune",v+V(-d*1.7,6,0),V(.5,2,2),tint,false,M.Neon)
    local l=Instance.new("PointLight",gem);l.Range=20;l.Color=gem.Color;l.Brightness=2
   end
  end
  for j=1,3 do part("Altar",chamber(0,j-.5,-25),V(17-j*3,1,10-j),"948377",true,M.Sandstone) end
  -- A broken nave, a tiled central aisle and a region-specific shrine.
  for j=-4,4 do
   local v=chamber(0,.05,j*5)
   part("Processional tile",v,V(6,.1,4.94),j%2==0 and "746889" or "5D5672",false,M.Marble)
   part("Inlay",v+V(0,.06,0),V(.84,.02,.84),tint,false,M.Neon).CFrame*=CFrame.Angles(0,.785,0)
   for _,side in {-1,1} do
    part("Edging",v+V(3*side,.05,0),V(.18,.1,4.96),"D5A358",false,M.Metal)
    local block=part("Fallen stone",v+V(side*(15+j%3),.55,0),V(3,1.8,2.1),"5F5665",true,M.Slate)
    block.CFrame*=CFrame.Angles(.23,j*i,.35)
   end
  end
  for j=-3,3 do
   local a=j*.39
   part("Shrine",chamber(5*math.sin(a),5+5*math.cos(a),-26),V(2,1.6,2.1),"D5A358",false,M.Metal,-a)
  end
  local heart=part("Heart",chamber(0,6,-25),V(2.75,2.75,2.75),tint,false,M.Neon,.785)
  local lamp=Instance.new("PointLight",heart);lamp.Color=heart.Color;lamp.Range=24;lamp.Brightness=3
  local function door(where,to,action)
   local a=part("Temple seal",where,V(3,4,1),tint,false,M.Neon)
   sign(a,action)
   interact(a,"Forgotten temple",action,function(p,s)
    if s.r and (s.r.combatUntil or 0)>workspace:GetServerTimeNow() then sync(p,s,"Finish combat first");return end
    p.Character:PivotTo(CFrame.new(to+V(0,4,0)))
    if s.r then s.r.waypoints=nil;s.r.velocity=Vector3.zero;rig.pose(s.r,to+V(3,0,0),0,false,false,0) end
    s.target=nil;s.mode="Follow";sync(p,s,action)
   end)
  end
  door(V(c[1],2,c[2]+20),chamber(0,0,21),"Enter temple")
  door(chamber(0,2,28),V(c[1],0,c[2]+24),"Return to cave")
  K.encounters[126+i]={zone=({3,4,5})[i],level=12+i*6,role="Hidden",species=({"Sylphid","Frostshell","Gargoyle"})[i],pos=chamber(0,0,-7)}
 end
end
return K
