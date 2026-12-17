local surface=require(game.ReplicatedStorage.BeastboundShared.Footing)
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local T=workspace.Terrain
local V,C,M=Vector3.new,Color3.fromRGB,Enum.Material
local L={}
local function sculpt()
 -- Write one tile at a time so high peaks don't dictate memory for every valley.
 local n=0
 -- WriteVoxels consumes each tile synchronously. Retain row arrays by height
 -- instead of allocating two new rows for every column on every pass.
 local mats,occ,storage={},{},{}
 for i=1,20 do mats[i]={};occ[i]={};storage[i]={} end
 local columns={}
 for i=1,20 do
  columns[i]={}
  for k=1,20 do columns[i][k]={0,M.Air,false} end
 end
 for ix=-1600,1520,80 do
  for iz=-2000,1920,80 do
   n+=1
   if n%16==0 then task.wait() end
   local high=4
   for i=1,20 do
    local x=ix+i*4-2
    for k=1,20 do
     local z=iz+k*4-2
     local h,water,path=A.sample(x,z)
     local mat=h>93 and M.Snow or h>46 and M.Rock or water<5 and M.Sand or path and M.Ground or M.Grass
     if h<46 and water>6 and not path and x>290 and math.abs(z)<170 then mat=M.LeafyGrass end
     local cave=false
     for _,c in ipairs(A.caves) do
      if math.abs(x-c[1])<10 and z>c[2]-10 and z<c[2]+52 then cave=true end
     end
     high=math.max(high,math.ceil(h/4)*4)
     if mat==M.Grass and (x*x+z*z<165^2 or math.noise(x/38,z/38)>.06) then mat=M.LeafyGrass end
     local zone=A.region(x,z)
     if (zone==5 or zone==6) and not path and water>4 then
      mat=h>38 or math.noise(x/46,z/46)>.49 and h>19
      mat=mat and M.Sandstone or M.Sand
     end
     if cave then mat=M.Slate end
     if math.abs(x)<53 and math.abs(z)<53 and not path then mat=M.LeafyGrass end
     local col=columns[i][k]
     col[1],col[2],col[3]=h-2,mat,cave
    end
   end
   local levels=high/4+5
   for i=1,20 do
    local a,b=mats[i],occ[i]
    for j=#a,levels+1,-1 do a[j]=nil;b[j]=nil end
    for j=1,levels do
     local y=(j-1)*4-20
     local pair=storage[i][j]
     if not pair then pair={table.create(20),table.create(20)};storage[i][j]=pair end
     local row,amount=pair[1],pair[2]
     a[j]=row;b[j]=amount
     for k=1,20 do
      local col=columns[i][k]
      local solid=math.clamp((col[1]-y)/4,0,1)
      if col[3] and y==-4 then solid=.5 end
      if col[3] and y>=0 and y<16 then row[k]=M.Air;amount[k]=0
      elseif y< -4 and solid<.5 then row[k]=M.Water;amount[k]=1
      else row[k]=solid>0 and col[2] or M.Air;amount[k]=solid end
     end
    end
   end
   T:WriteVoxels(Region3.new(V(ix,-20,iz),V(ix+80,high,iz+80)),4,mats,occ)
  end
 end
 T.WaterColor=C(32,139,165);T.WaterTransparency=.32;T.WaterWaveSize=.24;T.WaterWaveSpeed=11
end
function L.build(parent)
 local plate=workspace:FindFirstChild("Baseplate")
 if plate and plate:IsA("BasePart") then
  plate.Transparency=1;plate.CanCollide=false;plate.CanQuery=false
  for _,d in plate:GetChildren() do if d:IsA("Decal") then d.Transparency=1 end end
 end
 sculpt()
 T:SetMaterialColor(M.Sand,C(239,180,97))
 T:SetMaterialColor(M.Sandstone,C(194,111,54))
 T:SetMaterialColor(M.Grass,C(86,158,63))
 T:SetMaterialColor(M.LeafyGrass,C(86,153,58))
 T.WaterColor=C(36,167,171);T.WaterTransparency=.34;T.WaterReflectance=.18
 local rng=Random.new(405)
 local function part(name,size,pos,color,mat,solid)
  local o=Instance.new("Part")
  o.Name=name;o.Anchored=true;o.CanCollide=solid==true;o.CanQuery=o.CanCollide;o.CanTouch=false
  o.Size=size;o.Position=pos;o.Color=color;o.Material=mat or M.Wood;o.Parent=parent
  return o
 end
 local gold=C(252,196,102)
 local wood=C(101,67,45)
 local grey=C(84,99,105)
 for _,z in ipairs(A.bridges) do
  local x=A.river(z)
  for i=-11,11 do
   local y=.2+2*math.cos(i*math.pi/22)
   part("Bridge deck",V(4.05,.72,16),V(x+i*4,y,z),wood,M.WoodPlanks,true)
   for _,side in {-1,1} do
    part("Bridge rail",V(4.1,.44,.48),V(x+i*4,y+3,z+side*7.8),wood,M.Wood,true)
    if i%3==0 then
     part("Bridge pier",V(1,18,1),V(x+i*4,y-5,z+side*7.7),wood,M.Wood,true)
     part("Bridge light",V(.9,.8,.9),V(x+i*4,y+4.3,z+side*7.7),gold,M.Neon)
    end
   end
  end
 end
 local streamZ=A.brook(-600)
 for i=-9,9 do
  local y=.15+math.cos(i*math.pi/18)
  part("Grove footbridge",V(12,.6,4.05),V(-600,y,streamZ+i*4),wood,M.WoodPlanks,true)
  if i%3==0 then
   for _,side in {-1,1} do part("Footbridge post",V(1,16,1),V(-600+side*5.5,y-5,streamZ+i*4),wood,M.Wood,true) end
  end
 end
 -- The stream below the northwest bluff stays outside the main north road.
 for j=-3,3 do
  local at=V(-45+j*2.4,0,-125)
  local height=36-math.abs(j)*.26
  local stream=part("Blueveil",V(2.55,height+1,1.35),at+V(0,height*.5,0),C(106,222,231),M.Glass)
  stream.Transparency=.19;stream.CFrame*=CFrame.Angles(-.054,0,0)
  local lip=part("Crest",V(2.5,.65,4),at+V(0,height,-1.35),C(184,251,246),M.SmoothPlastic)
  local drops=Instance.new("ParticleEmitter",lip)
  drops.Texture="rbxasset://textures/particles/smoke_main.dds";drops.Rate=11;drops.Lifetime=NumberRange.new(.81,1.1)
  drops.Speed=NumberRange.new(24,31);drops.EmissionDirection=Enum.NormalId.Bottom;drops.Acceleration=V(0,-28,4)
  drops.Transparency=NumberSequence.new(.52,.95);drops.Size=NumberSequence.new(1.75,2.8)
  local foam=part("Foam",V(4,1.6,7),at+V(0,.53,1.8),C(210,255,255),M.SmoothPlastic)
  foam.Shape=Enum.PartType.Ball;foam.Transparency=.18
 end
 local pool=part("Blueveil Pool",V(.55,23,34),V(-45,.12,-117),C(34,175,189),M.SmoothPlastic)
 pool.Shape=Enum.PartType.Cylinder;pool.CFrame*=CFrame.Angles(0,0,math.pi*.5)
 for i=1,19 do
  local a=i*math.pi/19
  local b=part("Boulder",V(4,2+i%3,3),V(-45+math.cos(a)*16,.3,-117+math.sin(a)*11),grey,M.Slate)
  b.CFrame*=CFrame.Angles(.26,i,.34)
 end
 -- Two stepped falls on the shores of the lakes.
 for _,v in {{-137,-456},{254,136}} do
  local x,z=v[1],v[2]
  T:FillBall(V(x,10,z-39),39,M.Rock)
  for _,side in {-1,1} do
   for j=1,5 do
    local pos=V(x+side*(j*10+29),7,z-j*4-9)
    T:FillBall(pos,31-j*3,M.Rock)
    T:FillBall(pos+V(0,24-j*3,0),15-j,M.Grass)
    local b=part("Wet stone",V(9,8,12),pos+V(-7*side,-9,31),grey,M.Slate,true)
    b.CFrame*=CFrame.Angles(.2,j,.42)
   end
  end
  for i=-3,3 do
   local h=43+math.abs(i)*2
   part("Basalt",V(10,h+14,22),V(x+i*8,h/2-7,z-10),grey,M.Slate,true)
  end
  part("Upper pool",V(31,.8,14),V(x,45,z-4),C(116,195,224),M.Glass)
  for j=-2,2 do
   local fall=part("Cascade",V(6.3,50,2.5),V(x+j*5.7,20,z+4+math.sin(j)*.6),C(132,222,238),M.Glass)
   fall.Transparency=.29
   fall.CFrame*=CFrame.Angles(-.077,0,0)
   local lip=part("Whitewater",V(6,.4,1.8),V(x+j*5.7,44.8,z+3),C(201,244,249),M.Neon)
   local streak=Instance.new("ParticleEmitter",lip)
   streak.Texture="rbxasset://textures/particles/smoke_main.dds"
   streak.EmissionDirection=Enum.NormalId.Bottom;streak.Acceleration=V(0,-48,6)
   streak.Speed=NumberRange.new(19,28);streak.Rate=23;streak.Lifetime=NumberRange.new(.95,1.12)
   streak.Size=NumberSequence.new(1.8,3);streak.Squash=NumberSequence.new(-1.8)
   streak.Transparency=NumberSequence.new(.35,.85)
   local mist=Instance.new("ParticleEmitter",fall)
   mist.Texture="rbxasset://textures/particles/smoke_main.dds"
   mist.Rate=13;mist.Speed=NumberRange.new(28,42);mist.Lifetime=NumberRange.new(.55,.9)
   mist.EmissionDirection=Enum.NormalId.Bottom;mist.Acceleration=V(0,-35,1)
   mist.Size=NumberSequence.new(3,5);mist.Transparency=NumberSequence.new(.55,1)
   local foam=part("Spray",V(9,1.4,10),V(x+j*5.7,-3.7,z+7),C(193,237,246),M.SmoothPlastic)
   foam.Transparency=.45;foam.Shape=Enum.PartType.Ball
   local spray=mist:Clone();spray.EmissionDirection=Enum.NormalId.Top;spray.Speed=NumberRange.new(5,14);spray.Parent=foam
  end
 end
 require(script.Parent.FieldSites)(parent,part)
 local function nearFeature(x,z)
  for _,v in A.camps do if (x-v.x)^2+(z-v.z)^2<40^2 then return true end end
  for _,c in ipairs(A.caves) do if (x-c[1])^2+(z-c[2])^2<56^2 then return true end end
  for _,v in ipairs(A.routes) do if (x-v.x)^2+(z-v.z)^2<72^2 then return true end end
  return false
 end
 for i=1,1370 do
  local x,z=rng:NextNumber(-710,710),rng:NextNumber(-710,710)
  if i<590 then x=rng:NextNumber(-615,-125);z=rng:NextNumber(-480,135) end
  local y,water,path=A.sample(x,z)
  if path or water<8 or y>83 or x*x+z*z<160^2 or nearFeature(x,z) then continue end
  local zone=A.region(x,z)
  y=surface(x,z,y)
  local h=rng:NextNumber(11,26)
  local pine=zone==4 or i%4==0
  if (zone==5 or zone==6) and i%5~=0 then continue end
  local leaf=zone==3 and C(44,137,126) or zone==6 and C(195,130,53) or C(43,105,65)
  if i%6==0 then
   local rock=part("Outcrop",V(h*.6,h*.45,h*.58),V(x,y-1,z),grey,M.Slate,true)
   rock.CFrame*=CFrame.Angles(.23,i,.4)
  else
   part("Bark",V(2.1,h+3,2.1),V(x,y+h/2-2,z),wood,M.Wood,true)
   for j=1,3 do
    local width=pine and (4-j)*4 or h*.66
    local offset=pine and V(0,h*.5+j*4,0) or V(math.sin(j*2)*4,h-5+j*2,math.cos(j*2)*4)
    local crown=part("Foliage",V(width,9,width),V(x,y,z)+offset,leaf:Lerp(C(158,196,96),j*.083),M.Grass)
    if not pine then crown.Shape=Enum.PartType.Ball else crown.CFrame*=CFrame.Angles(0,j*.64,0) end
   end
   if i%3==0 then
    local soil=surface(x+2,z,y)
    local cap=part("Mushroom",V(2,.9,2),V(x+2,soil+.72,z),zone==3 and C(107,234,220) or C(205,102,64),zone==3 and M.Neon or M.SmoothPlastic)
    cap.Shape=Enum.PartType.Ball
    part("Stem",V(.55,1.6,.55),V(x+2,soil-.14,z),C(213,194,144))
   end
  end
 end
 for i,v in ipairs(A.routes) do
  if v.lakeX then
   local side=math.sign(v.x)
   local canvas=C(239,156,82):Lerp(C(52,175,172),(i%5)/4)
   for _,bank in {-1,1} do
    local hub=V(v.x+12*side,0,v.z+bank*23)
    for _,a in {-1,1} do
     for _,b in {-1,1} do part("Tent pole",V(.39,8,.39),hub+V(a*5,3.5,b*4),wood,M.Wood) end
     local roof=part("Canvas",V(7,.46,11),hub+V(a*3,8,0),canvas,M.Fabric)
     roof.CFrame*=CFrame.Angles(0,0,-a*.4)
     part("Bench",V(7,1,1.4),hub+V(0,.6,a*3),wood,M.WoodPlanks)
    end
    local lamp=part("Lantern",V(.9,1.45,.9),hub+V(0,6,-bank*4),gold,M.Neon)
    local bulb=Instance.new("PointLight",lamp);bulb.Color=gold;bulb.Range=15;bulb.Brightness=1.6
   end
   local anchor=V(v.lakeX-side*128,0,v.z)
   part("Fishing pier",V(29,.72,8),anchor,wood,M.WoodPlanks,true)
   for _,s in {-1,1} do
    for j=-1,1 do
     local at=anchor+V(j*12,-6,s*3.7)
     part("Mooring post",V(.9,16,.9),at,wood,M.Wood,true)
     part("Cap",V(1,1,1),at+V(0,8,0),gold,M.Metal)
     if j==side then part("Pier lantern",V(.76,1.4,.76),at+V(0,9,0),gold,M.Neon) end
    end
   end
  end
  local center=V(v.x,0,v.z)
  local plinth=part("Waystone_"..i,V(10,.65,10),center+V(0,.3,0),grey,M.Slate,true)
  local base=center+V(-4,3,-4)
  part("Obelisk",V(2,6,2),base,grey,M.Slate,true)
  local gem=part("Beacon",V(1.9,1.9,1.9),base+V(0,4.5,0),C(99,244,218),M.Neon)
  gem.CFrame*=CFrame.Angles(.72,0,.78)
  local glow=Instance.new("PointLight",gem);glow.Color=gem.Color;glow.Range=14
  local prompt=Instance.new("ProximityPrompt",plinth)
  prompt.Name="Waypoint";prompt.ObjectText=v.name;prompt.ActionText="Open atlas";prompt.KeyboardKeyCode=Enum.KeyCode.R
  prompt.RequiresLineOfSight=false;prompt.MaxActivationDistance=12
 end
 for i,c in ipairs(A.caves) do
  local at=V(c[1],0,c[2])
  part("Vault floor",V(17,.5,47),at+V(0,-.12,14),grey,M.Slate,true)
  for j=1,10 do
   local crystal=part("Cavern crystal",V(2,3+j%5,2),at+V(j%2==0 and 7 or -7,1,j*3),C(82,181,230),M.Neon)
   crystal.CFrame*=CFrame.Angles(.2,j,.37)
   if j%3==0 then local light=Instance.new("PointLight",crystal);light.Color=crystal.Color;light.Range=16 end
  end
  local chest=part("Cache_"..i,V(5,3,3),at+V(0,1.5,1),wood,M.WoodPlanks,true)
  for _,dx in {-1.6,1.6} do part("Brass",V(.4,3.15,3.12),chest.Position+V(dx,0,0),gold,M.Metal) end
  part("Latch",V(.9,.9,.32),chest.Position+V(0,.15,1.5),gold,M.Neon)
  local prompt=Instance.new("ProximityPrompt",chest)
  prompt.RequiresLineOfSight=false;prompt.ObjectText="Lost reliquary";prompt.ActionText="Claim relic";prompt.HoldDuration=.7;prompt.KeyboardKeyCode=Enum.KeyCode.R
 end
end
return L
