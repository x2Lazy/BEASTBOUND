local surface=require(game.ReplicatedStorage.BeastboundShared.Footing)
-- Decorative landmarks live beside the camp route. Paths remain traversable.
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V,M,H=Vector3.new,Enum.Material,Color3.fromHex
local offsets=A.offsets
local function build(parent)
 for i,offset in ipairs(offsets) do
  local v=A.zones[i]
  local x,z=v.x+offset[1],v.z+offset[2]
  local y=A.sample(x,z)
  local origin=V(x,y,z)
  local tint=H(A.camps[i].tint)
  local wood=H("694636")
  local limestone=H("DFC89A")
  local stone=H("465968")
  local folder=Instance.new("Folder",parent);folder.Name=A.landmarks[i]
  local function block(name,pos,size,col,mat,tilt,yaw,round)
   local p=Instance.new("Part");p.Name=name;p.Anchored=true
   local solid=name=="Mill" or name=="Redwood" or name=="Bastion" or name=="Fluted pillar" or name=="Moonstone" or name=="Spire" or name=="Ochre stratum"
   p.CanCollide=solid;p.CanQuery=solid;p.CanTouch=false;p.CastShadow=size.Magnitude>6
   p.Size=size;p.Material=mat or M.Slate;p.Color=col
   p.CFrame=CFrame.new(origin+pos)*CFrame.Angles(0,yaw or 0,tilt or 0)
   if solid then
    local base=p.CFrame*V(0,-size.Y/2,0)
    local extra=base.Y-surface(base.X,base.Z,y)+1
    if extra>0 then
     p.Size+=V(0,extra,0)
     p.CFrame*=CFrame.new(0,-extra/2,0)
    end
   end
   if round then p.Shape=Enum.PartType.Ball end
   p.Parent=folder;return p
  end
  local function beam(a,b,width,col,mat)
   local p=block("Beam",(a+b)*.5,V(width,width,(b-a).Magnitude+.2),col,mat)
   p.CFrame=CFrame.lookAt(origin+(a+b)*.5,origin+b)
   return p
  end
  local function arch(rad,cy,depth,col)
   for j=0,11 do
    local a,b=j*math.pi/12,(j+1)*math.pi/12
    beam(V(math.cos(a)*rad,cy+math.sin(a)*rad,0),V(math.cos(b)*rad,cy+math.sin(b)*rad,0),depth,col,M.Slate)
   end
  end
  local function pennant(x,h,z)
   block("Standard",V(x,h*.5-1,z),V(.45,h+2,.45),wood,M.Wood)
   block("Silk",V(x+1.8,h-3,z),V(3.6,5.5,.18),tint,M.Fabric)
   block("Hem",V(x+1.8,h-5.4,z),V(3.7,.35,.23),limestone,M.Fabric)
  end
  if i==1 then
   -- Oakheart's four-sail mill.
   for j=0,3 do
    block("Mill",V(0,j*5+1,0),V(12-j,6,12-j),limestone,M.Brick)
    block("Band",V(0,j*5+3,0),V(12.4-j,.52,12.4-j),wood,M.Wood)
   end
   for j=1,5 do block("Shingles",V(0,18+j,0),V(14-j*2,1.3,14-j*2),H("954537"),M.WoodPlanks) end
   for _,s in {-1,1} do
    block("Window",V(s*3,9,-5.61),V(1.55,2.5,.4),tint,M.Neon)
    pennant(s*10,10,4)
   end
   block("Door",V(0,2.8,-6.04),V(3.6,5.8,.39),wood,M.WoodPlanks)
   local hub=V(0,16,-7.3)
   block("Axle",hub,V(3,3,3),wood,M.Wood,0,0,true)
   for j=1,4 do
    local a=j*math.pi/2+.55
    local d=V(math.cos(a),math.sin(a),0)
    beam(hub,hub+d*14,.68,wood,M.Wood)
    block("Sail",hub+d*8+V(-d.Y,d.X,0)*1.5,V(10,2.8,.26),H("FFF0C6"),M.Fabric,a)
   end
  elseif i==2 then
   for _,s in {-1,1} do
    block("Redwood",V(s*9,10,0),V(5,36,6),wood,M.Wood)
    for j=1,5 do
     local a=j*2.4
     block("Canopy",V(s*10+math.sin(a)*7,23+j*2,math.cos(a)*6),V(17,11,15),j%2==0 and H("5E9B44") or H("29634D"),M.Grass,0,a,true)
    end
    beam(V(0,14,0),V(s*10,8,0),1.1,wood,M.Wood)
    beam(V(s*10,18,0),V(s*5,18,0),.3,wood,M.Wood)
   end
   block("Lookout",V(0,15,0),V(24,1,7),wood,M.WoodPlanks)
   for j=-4,4 do block("Railing",V(j*2.4,16.6,-3),V(.4,3,.4),wood,M.Wood) end
   block("Handrail",V(0,18,-3),V(23,.37,.47),limestone,M.Wood)
  elseif i==3 then
   arch(12,8,2.6,stone);arch(10,8,.4,tint)
   for _,s in {-1,1} do block("Moonstone",V(s*12,2,0),V(3,13,4),stone) end
   block("Lunar pearl",V(0,13,0),V(5,5,5),tint,M.Neon,0,0,true)
   for j=1,13 do block("Wisp",V(math.sin(j*2)*10,3+j*.56,math.cos(j*2)*7),V(.4,.4,.4),tint,M.Neon,.7) end
  elseif i==4 then
   for j=-3,3 do
    local h=37-math.abs(j)*6
    local pos=V(j*4,h/2-6,math.sin(j)*5)
    block("Spire",pos,V(5,h+6,6),stone,M.Slate,j*-.11,j)
    block("Frost",pos+V(j*.9,h*.45,0),V(5,7,6),H("D5EFF7"),M.Glacier,j*-.11,j)
   end
   pennant(-17,17,-8)
  elseif i==5 then
   for j=-2,2 do
    local h=20-math.abs(j)*3
    block("Fluted pillar",V(j*8,h*.5-3,0),V(4,h+6,5),limestone,M.Sandstone,j==2 and -.22 or 0)
    block("Capital",V(j*8,h,0),V(6,2,6),tint,M.Sandstone)
   end
   block("Lintel",V(0,21,0),V(23,2,6),limestone,M.Sandstone)
   block("Solar seal",V(0,22,-3),V(6,6,1),tint,M.Neon,.785)
  elseif i==6 then
   arch(15,6,6,H("9A573F"))
   for _,s in {-1,1} do
    for j=0,3 do block("Ochre stratum",V(s*16,j*3-3,0),V(16-j*2,4,18-j),j%2==0 and H("AA6044") or H("CF8655"),M.Sandstone,0,j*.08) end
    pennant(s*10,14,-10)
   end
  else
   for _,s in {-1,1} do
    block("Bastion",V(s*12,11,0),V(7,30,9),stone,M.Basalt,-s*.08)
    block("Ember",V(s*12,15,-4.6),V(.8,19,.38),tint,M.Neon,-s*.08)
    pennant(s*8,18,-5)
   end
   beam(V(-14,20,0),V(0,26,0),3,stone,M.Basalt)
   beam(V(14,20,0),V(0,26,0),3,stone,M.Basalt)
   block("Crest",V(0,23,0),V(5,5,4),tint,M.Neon,.785)
  end
 end
end
return build
