local W={}
function W.build(origin,parent)
 require(script.Parent.Landscape).build(parent)
 require(script.Parent.Landmarks)(parent)
 origin+=Vector3.new(0,.65,0)
 local rng=Random.new(9123)
 local function p(name,size,pos,color,material,shape) local a=Instance.new(shape or "Part");a.Name=name;a.Size=size;a.Position=origin+pos;a.Anchored=true;a.Color=color;a.Material=material or Enum.Material.Grass;a.Parent=parent;return a end
 -- The flat plaza keeps a continuous grass foundation while terrain streams.
 local bed=p("Oakheart meadow",Vector3.new(204,2,204),Vector3.new(0,-origin.Y-1.08,0),Color3.fromRGB(86,153,58),Enum.Material.Grass)
 bed.CanQuery=false;bed.CanTouch=false
 local grass=Color3.fromRGB(91,145,65);local stone=Color3.fromRGB(113,122,125);local wood=Color3.fromRGB(91,64,43)
 for _,z in ipairs({-1990,1990}) do p("Border ridge",Vector3.new(3200,150,20),Vector3.new(0,125,z),stone,Enum.Material.Slate) end
 for _,x in ipairs({-1590,1590}) do p("Border ridge",Vector3.new(20,150,4000),Vector3.new(x,125,0),stone,Enum.Material.Slate) end
 for _,axis in ipairs({true,false}) do p("Kingdom road",axis and Vector3.new(310,.2,18) or Vector3.new(18,.2,310),Vector3.new(0,-.9,0),Color3.fromRGB(166,143,100),Enum.Material.Ground) end
 for _,x in ipairs({-32,32}) do for _,z in ipairs({-32,32}) do
 local function room(tag,w,h,d,dx,dy,dz,color,material)
  return p(tag,Vector3.new(w,h,d),Vector3.new(x+dx,dy,z+dz),color,material or Enum.Material.WoodPlanks)
 end
 local plaster=Color3.fromRGB(218,185,134)
 room("Floor",18,.5,16,0,-.7,0,wood)
 room("Back wall",18,12,.65,0,5,7.75,plaster)
 room("Door frame",6,3,.7,0,9.5,-7.75,wood)
 for _,side in {-1,1} do
  room("Front",6,12,.6,side*6,5,-7.75,plaster)
  room("Wall",.6,12,16,side*8.7,5,0,plaster)
  room("Jamb",.42,9,.9,side*3,3.5,-7.75,wood)
 end
 room("Woven runner",5,.1,11,0,-.4,-1,Color3.fromRGB(38,106,109),Enum.Material.Fabric)
 room("Table",4,.35,6,5,2.6,1,wood)
 for _,a in {-1,1} do for _,b in {-1,1} do room("Table leg",.4,3,.4,5+1.6*a,1,1+2.5*b,wood) end end
 room("Bench",1.1,1.5,5,2.4,.35,1,wood)
 room("Bookcase",2,7,7,-7,3,2,wood)
 for j=1,3 do
  room("Shelf",2.6,.28,7.2,-6.7,2*j-2,2,wood)
  for n=1,8 do
   room("Volume",.75,1+n%3*.23,.54,-5.9,2*j-1.2,2+n*.74-3.5,Color3.fromHSV((n*.12+j*.3)%1,.57,.64))
  end
 end
 room("Bunk",6,1.4,3,0,.28,5.6,wood)
 room("Quilt",5.5,.46,2.75,0,1.15,5.6,Color3.fromHSV((x+z+65)/150,.63,.64),Enum.Material.Fabric)
 room("Pillow",1.5,.56,2.55,-2,1.53,5.6,Color3.fromRGB(245,225,196),Enum.Material.Fabric)
 local candle=room("Hearth light",.6,1.5,.6,5,3.55,-.6,Color3.fromRGB(255,202,120),Enum.Material.Neon)
 local light=Instance.new("PointLight",candle);light.Color=candle.Color;light.Range=19;light.Brightness=1.7

 for _,side in ipairs({-1,1}) do local roof=p("Roof",Vector3.new(12,1.2,19),Vector3.new(x+side*5,13,z),Color3.fromRGB(111,52,39),Enum.Material.WoodPlanks);roof.CFrame*=CFrame.Angles(0,0,-side*.45) end
 end end
 for i=1,12 do local a=i*math.pi/6;p("Ancient arena pillar",Vector3.new(6,18,6),Vector3.new(400+math.cos(a)*55,8,400+math.sin(a)*55),stone,Enum.Material.Cobblestone) end
 p("Arena floor",Vector3.new(100,.3,100),Vector3.new(400,-.8,400),Color3.fromRGB(155,145,119),Enum.Material.Cobblestone)
 local portal=p("Frostfall portal",Vector3.new(12,17,2),Vector3.new(0,8,650),Color3.fromRGB(110,180,255),Enum.Material.Neon);portal.CanCollide=false;portal.CanQuery=false;local prompt=Instance.new("ProximityPrompt");prompt.ActionText="World locked";prompt.ObjectText="Frostfall · future world";prompt.Parent=portal
 local lighting=game:GetService("Lighting");lighting.ClockTime=14;lighting.Brightness=2;lighting.Ambient=Color3.fromRGB(100,112,125);lighting.OutdoorAmbient=Color3.fromRGB(145,150,160);local atmosphere=Instance.new("Atmosphere");atmosphere.Density=.22;atmosphere.Haze=1.1;atmosphere.Color=Color3.fromRGB(210,229,245);atmosphere.Parent=lighting
 -- Raise the scenery above the template floor and soften the skyline around Oakheart.
 local V,C=Vector3.new,Color3.fromRGB
 local M=Enum.Material
 local bark=C(89,56,41)
 local glow=C(255,202,104)
 local teal=C(29,111,110)
 local function detail(name,size,pos,col,mat)
  local item=p(name,size,pos,col,mat or M.Wood)
  item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
  return item
 end
 local function lamp(pos)
  detail("Lantern post",V(.46,6,.46),pos+V(0,2.1,0),bark)
  detail("Lantern cap",V(1.75,.35,1.75),pos+V(0,6.5,0),bark)
  local bulb=detail("Amber glass",V(1.15,1.5,1.15),pos+V(0,5.6,0),glow,M.Neon)
  local light=Instance.new("PointLight",bulb)
  light.Color=glow;light.Range=13;light.Brightness=1.25
 end
 for _,x in {-32,32} do
  for _,z in {-32,32} do
   local face=z-8.23
   for _,side in {-1,1} do
    detail("Corner beam",V(.8,12,.8),V(x+side*8.65,5,face),bark)
    detail("Window trim",V(4,4.8,.4),V(x+side*5.4,5,face),bark)
    detail("Lit window",V(3.4,4,.4),V(x+side*5.4,5,face-.12),glow,M.Neon)
    detail("Mullion",V(.22,4,.4),V(x+side*5.4,5,face-.23),bark)
    detail("Crossbar",V(3.5,.22,.4),V(x+side*5.4,5,face-.24),bark)
    detail("Oak brace",V(.65,12,.65),V(x+side*8.8,5,z+7.9),bark)
    for _,endZ in {-8.1,8.1} do
     detail("Gable trim",V(10,.55,.6),V(x+side*4.5,12.9,z+endZ),bark).CFrame*=CFrame.Angles(0,0,-side*.45)
    end
   end
   for i=1,6 do
    detail("Gable",V(19-i*2.9,.85,16),V(x,10.55+i*.74,z),C(201,169,123),M.WoodPlanks)
   end
   detail("Porch awning",V(6,.45,3),V(x,7,face-1.1),teal,M.Fabric).CFrame*=CFrame.Angles(-.18,0,0)
   detail("Lintel",V(19,.7,17),V(x,10.8,z),bark)
   for _,side in {-1,1} do
    for j=1,5 do
     local pos=V(x+side*(j*2.05-.85),16.42-j, z)
     local shingle=detail("Glazed tile",V(2.6,.45,20),pos,j%2==0 and C(203,65,47) or C(177,49,44),M.Slate)
     shingle.CFrame*=CFrame.Angles(0,0,-side*.45)
    end
    for j=1,2 do
     local beam=detail("Cross brace",V(.36,5,.4),V(x+side*5.55,8.35,z+8.42),bark)
     beam.CFrame*=CFrame.Angles(0,0,side*(j==1 and .85 or -.85))
    end
   end
   detail("Chimney",V(2.2,6,2.2),V(x+5,14,z+4),stone,M.Brick)
   lamp(V(x-10,0,z-9))
   for j=1,4 do
    detail("Fence rail",V(4,.35,.45),V(x-10-j*2,1,z+9),bark)
    detail("Post",V(.52,3,.52),V(x-10-j*2, .45,z+9),bark)
   end
  end
 end
 for _,side in {-1,1} do
  for _,a in {-1,1} do
   local pos=V(a*10,0,side*49)
   p("Oakheart gate",V(1.8,15,1.8),pos+V(0,6.5,0),bark,M.Wood)
   detail("Gate footing",V(3.4,4,3.4),pos+V(0,1,0),stone,M.Cobblestone)
   detail("Banner",V(3,.2,8),pos+V(a*2.4,9,0),teal,M.Fabric).CFrame*=CFrame.Angles(math.pi/2,0,0)
   detail("Gold hem",V(3,.4,.3),pos+V(a*2.4,5,0),glow,M.Metal)
   lamp(pos+V(-a*2,0,-side*2))
  end
  detail("Arch beam",V(31,1,2),V(0,14,side*49),bark)
  detail("Arch crest",V(3,3,2.3),V(0,14,side*49),glow,M.Metal).CFrame*=CFrame.Angles(0,0,.785)
  for j=3,10 do
   for _,a in {-1,1} do
    detail("Curb",V(1,.52,5.6),V(a*9,-.7,j*6*side),C(140,130,112),M.Cobblestone)
    detail("Curb",V(5.6,.52,1),V(j*6*side,-.7,a*9),C(140,130,112),M.Cobblestone)
   end
  end
 end
 for _,z in {-22,22} do
  for j=-6,6 do
   local y=10.7+j*j*.076
   detail("Festoon",V(2,.09,.1),V(j*1.9,y,z),bark).CFrame*=CFrame.Angles(0,0,j*.08)
   local pennant=detail("Pennant",V(1.07,1.07,.1),V(j*1.9,y-.7,z),({teal,glow,C(232,79,52)})[j%3+1],M.Fabric)
   pennant.CFrame*=CFrame.Angles(0,0,.785)
  end
 end
 local function tree(x,z,h,autumn)
  p("Oak",V(2,h,2),V(x,h/2-1.25,z),bark,M.Wood)
  for j=1,4 do
   local a=j*2.1
   local pos=V(x+math.cos(a)*3,h+j*1.45-3,z+math.sin(a)*3)
   local crown=detail("Canopy",V(10,8,10),pos,autumn and C(175+j*16,78+j*17,39) or C(43+j*12,96+j*13,68),M.Grass)
   crown.Shape=Enum.PartType.Ball
  end
 end
 local villageCamp=require(game.ReplicatedStorage.BeastboundShared.Atlas).camps[1]
 local function outsideCamp(x,z)
  return (x-44)^2+(z-86)^2>18^2 and (x-villageCamp.x)^2+(z-villageCamp.z)^2>28^2
 end
 for i=1,64 do
  local a=i*2.4
  local r=rng:NextNumber(76,185)
  local x,z=math.cos(a)*r,math.sin(a)*r
  if outsideCamp(x,z) and math.abs(x)>14 and math.abs(z)>14 then tree(x,z,rng:NextNumber(10,23),i%5==0) end
 end
 for _,x in {-17,17} do for _,z in {-17,17} do tree(x,z,13,x*z>0) end end
 for i=1,170 do
  local a=i*2.4
  local r=rng:NextNumber(14,150)
  local x,z=math.cos(a)*r,math.sin(a)*r
  if outsideCamp(x,z) and math.abs(x)>10 and math.abs(z)>10 then
   local pos=V(x,-.65,z)
   local bush=detail("Fern",V(2.6,1.5,2),pos,C(57,121,63),M.Grass)
   bush.Shape=Enum.PartType.Ball
   for j=1,3 do
    local petal=detail("Wildflower",V(.43,.4,.43),pos+V(j*.44-.9,rng:NextNumber(.6,1),math.sin(j*3.5)),({glow,C(221,205,255),C(245,135,105)})[i%3+1],M.SmoothPlastic)
    petal.CFrame*=CFrame.Angles(.4,j,.35)
   end
  end
 end
 for i=1,38 do
  local a=math.pi*2*i/38
  local h=rng:NextNumber(66,205)
  local center=V(math.sin(a)*880,-1,math.cos(a)*880)
  local mountain=detail("Distant ridge",V(192,h,195),center,C(85,107,124),M.Slate)
  mountain.CFrame*=CFrame.Angles(.4,a,.55)
  if h>146 then
   detail("Snow line",V(77,68,75),center+V(0,h*.52,0),C(227,236,232),M.Snow).CFrame*=CFrame.Angles(.44,a,.6)
  end
 end
 for i=1,12 do
  local a=i*math.pi/6
  local x,z=-325+math.sin(a)*22,-324+math.cos(a)*22
  tree(x,z,26,false)
  local bloom=detail("Spirit crystal",V(2,8,2),V(x+3,2,z+2),C(102,222,198),M.Neon)
  bloom.CFrame*=CFrame.Angles(.2,a,.24)
 end
 for i=1,8 do
  local x=-300+i*4.5
  local h=rng:NextNumber(6,16)
  p("Broken colonnade",V(4,h,4),V(x,h/2-1,357),stone,M.Cobblestone)
  detail("Moss cap",V(5,1,5),V(x,h-.6,357),grass,M.Grass)
 end
 local spawn=workspace:FindFirstChildWhichIsA("SpawnLocation",true)
 if spawn and spawn.Name=="SpawnLocation" then
  spawn.Transparency=1
  for _,obj in spawn:GetChildren() do
   if obj:IsA("Decal") then obj.Transparency=1 end
  end
 end
 local function disc(name,x,y,z,r,col,mat)
  local item=detail(name,V(.12,r*2,r*2),V(x,y,z),col,mat)
  item.Shape=Enum.PartType.Cylinder
  item.CFrame*=CFrame.Angles(0,0,math.pi/2)
 end
 disc("Plaza",0,-.68,0,13,C(151,136,110),M.Cobblestone)
 disc("Seal border",0,-.55,0,8.8,C(201,154,71),M.Metal)
 disc("Seal",0,-.48,0,8.35,C(34,76,80),M.Slate)
 for i=1,8 do
  local a=i*math.pi/4
  detail("Compass inlay",V(.35,.09,5),V(math.sin(a)*4.5,-.38,math.cos(a)*4.5),glow,M.Metal).CFrame*=CFrame.Angles(0,a,0)
 end
 for _,x in {-1,1} do
  for _,z in {-32,32} do
   for _,dz in {-4,4} do
    local xx=x*22.88
    detail("Window",V(.33,4,3.4),V(xx,5,z+dz),glow,M.Neon)
    for _,s in {-1,1} do
     detail("Shutter",V(.6,4.5,1.1),V(xx,5,z+dz+s*2.15),teal)
     detail("Frame",V(.6,.38,4.1),V(xx,5+s*2,z+dz),bark)
    end
    detail("Mullion",V(.48,4,.24),V(xx,5,z+dz),bark)
    detail("Crossbar",V(.48,.2,3.8),V(xx,5,z+dz),bark)
    detail("Window box",V(1.45,.95,5),V(xx,2.7,z+dz),bark)
    for j=-2,2 do
     detail("Marigold",V(.6,.65,.53),V(xx-x*.45,3.45,z+dz+j*.82),j%2==0 and C(247,128,54) or C(221,84,96),M.Grass)
    end
   end
   detail("Timber",V(.58,1,16),V(x*23,8,z),bark)
  end
  local pos=V(x*16,0,-32)
  for _,side in {-1,1} do
   detail("Market pole",V(.32,7,.32),pos+V(0,2.4,side*4),bark)
  end
  for j=-4,4 do
   local tint=j%2==0 and C(253,211,138) or x<0 and C(175,63,47) or teal
   detail("Market canopy",V(6.2,.22,1.03),pos+V(0,6,j),tint,M.Fabric).CFrame*=CFrame.Angles(0,0,x*.18)
   detail("Valance",V(.18,.88,1.03),pos+V(-3*x,5.08,j),tint,M.Fabric)
  end
  p("Produce stall",V(2.6,3.2,8),pos+V(0,.44,0),wood,M.WoodPlanks)
  for j=-1,1 do
   for k=1,6 do
    local fruit=detail("Harvest",V(.64,.64,.64),pos+V(k%2-.5,2.32,j*2.5+math.floor((k-1)/2)*.68-.68),({C(238,162,41),C(158,192,69),C(193,55,52)})[j+2],M.SmoothPlastic)
    fruit.Shape=Enum.PartType.Ball
   end
  end
 end
 lighting.ClockTime=16
 lighting.ShadowSoftness=.35
 lighting.EnvironmentDiffuseScale=.52
 lighting.EnvironmentSpecularScale=.38
 local grade=Instance.new("ColorCorrectionEffect",lighting)
 grade.Contrast=.095;grade.Saturation=.17;grade.TintColor=C(255,248,231)
 local sun=Instance.new("SunRaysEffect",lighting)
 sun.Intensity=.073;sun.Spread=.72
end
return W
