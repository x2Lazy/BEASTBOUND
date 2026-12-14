local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V,M,H=Vector3.new,Enum.Material,Color3.fromHex
local function build(parent,part)
 local rng=Random.new(407)
 local bark,rope,brass=H("694739"),H("DEC795"),H("F8BF62")
 local function make(name,pos,size,color,mat,roll,turn)
  local p=part(name,size,pos,color,mat)
  if size.Magnitude<4 then p.CastShadow=false end
  p.CFrame*=CFrame.Angles(0,turn or 0,roll or 0)
  return p
 end
 local function orb(name,pos,size,color,mat)
  local p=make(name,pos,size,color,mat)
  p.Shape=Enum.PartType.Ball
  return p
 end
 for i,c in ipairs(A.camps) do
  local origin=V(c.x,A.sample(c.x,c.z),c.z)
  local tint=H(c.tint)
  local function at(x,y,z) return origin+V(x,y,z) end
  -- Canvas lean-to, pegged guy lines, bedrolls and supply crates.
  make("Platform",at(0,.18,0),V(13,.44,10),bark,M.WoodPlanks)
  for _,s in {-1,1} do
   make("Canvas",at(s*3.3,5.9,0),V(8.42,.26,12),tint,M.Fabric,-s*.62)
   make("Canvas seam",at(s*3.3,6,-5.94),V(8.42,.38,.24),rope,M.Fabric,-s*.62)
   make("Bedroll",at(s*3,.64,0),V(3,.48,6),tint:Lerp(bark,.45),M.Fabric)
   make("Pillow",at(s*3,.97,2.3),V(2.9,.49,1.2),rope,M.Fabric)
   for _,z in {-4.5,4.5} do
    make("Pole",at(s*5.8,2.3,z),V(.36,5.5,.36),bark,M.Wood)
    make("Guy rope",at(s*7.5,2,z),V(.085,5,.085),rope,M.Fabric,s*.57)
    make("Peg",at(s*8.9,.29,z),V(.32,1.3,.32),bark,M.Wood)
   end
   make("Store",at(s*10,1,3),V(2.6,2,2.6),bark,M.WoodPlanks)
   make("Binding",at(s*10,1,3),V(.29,2.1,2.7),brass,M.Metal)
  end
  make("Ridge",at(0,8.34,0),V(.32,.33,13),bark,M.Wood)
  make("Supply post",at(-7,3,-7),V(.42,7,.42),bark,M.Wood)
  local sign=make("Survey_"..i,at(-7,4.6,-7),V(5,2,.55),bark,M.WoodPlanks)
  local prompt=Instance.new("ProximityPrompt",sign)
  prompt.ActionText="Check supplies";prompt.ObjectText=c.name;prompt.KeyboardKeyCode=Enum.KeyCode.R
  prompt.RequiresLineOfSight=false;prompt.MaxActivationDistance=11
  for k=1,9 do
   local a=k*math.pi*2/9
   orb("Hearth",at(math.cos(a)*2,.39,-10+math.sin(a)*2),V(1.47,1.05,1.43),H("687074"),M.Slate)
  end
  local fire=orb("Coals",at(0,.53,-10),V(2.6,.56,2.6),brass,M.Neon)
  local flame=Instance.new("Fire",fire);flame.Heat=3;flame.Size=3
  local light=Instance.new("PointLight",fire);light.Color=brass;light.Range=18;light.Brightness=2
  for _,x in {-4,4} do make("Log seat",at(x,.71,-10),V(1.45,1.5,6),bark,M.Wood) end
  local pool=orb("Spring",at(14,.18,-6),V(10,.54,8),H("459EAB"),M.Glass)
  pool.Transparency=.16
  for j=1,15 do
   local a=j*math.pi*2/15
   local pos=at(14+5*math.cos(a),.29,-6+4*math.sin(a))
   orb("Spring stone",pos,V(2,rng:NextNumber(.65,1.48),2),H("74797A"),M.Slate)
   if j%3==0 then make("Reeds",pos+V(0,1,0),V(.24,3,.3),H("92AB52"),M.Grass,.2) end
  end
  for j=1,8 do
   local pos=at(-14+math.sin(j)*3,1,-6+math.cos(j)*3)
   orb("Forage",pos,V(3.5,2.6,3),H("587A39"),M.Grass)
   orb("Fruit",pos+V(.5,1.1,-.4),V(.75,.72,.78),H("DD623C"),M.SmoothPlastic)
  end
  -- Follow the ground at each marker, even along sloping approaches.
  local zone=A.zones[i]
  for j=1,6 do
   local t=j/7
   local x,z=c.x+(zone.x-c.x)*t,c.z+(zone.z-c.z)*t
   local y,water=A.sample(x,z)
   if water>4 and i~=1 then
    make("Trail marker",V(x,y+1.4,z),V(.45,4,.45),bark,M.Wood)
    make("Trail ribbon",V(x,y+3,z),V(1.6,.77,.24),tint,M.Fabric,.16)
   end
  end
 end
 -- Regional ground cover and water margins. No extra collision or touch work.
 for j=1,580 do
  local x,z=rng:NextNumber(-660,660),rng:NextNumber(-655,655)
  if j<=135 then x=A.river(z)+(j%2==0 and 1 or -1)*rng:NextNumber(22,33) end
  local y,w,path=A.sample(x,z)
  if path or w<4 or x*x+z*z<120^2 then continue end
  local region=A.region(x,z)
  local c=H(A.camps[region].tint)
  local origin=V(x,y,z)
  if w<17 then
   for k=-1,1 do make("Rush",origin+V(k*.63,.96,k*.55),V(.23,3.6,.3),H("97A962"),M.Grass,k*.19) end
  elseif region==4 or region==7 then
   for k=-1,1 do
    make("Crystal seam",origin+V(k*1.3,.76,0),V(1.14,k==0 and 5 or 3.5,1.3),c,k==0 and M.Glass or M.Slate,-k*.37,j)
   end
  elseif region==5 then
   make("Fallen masonry",origin,V(7,3,3),H("AC946D"),M.Sandstone,.24,j)
   make("Keystone",origin+V(0,1,0),V(2,2,3.3),c,M.Sandstone,.24,j)
  else
   for k=1,3 do
    local p=origin+V(math.cos(k*2)*1.4,.23,math.sin(k*2)*1.4)
    orb("Ground cover",p,V(3,1.9,2.9),region==6 and H("B3944B") or H("47714A"),M.Grass)
    orb("Bloom",p+V(0,1,0),V(.68,.55,.75),c,region==3 and M.Neon or M.SmoothPlastic)
   end
  end
 end
end
return build
