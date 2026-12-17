local B=require(script.Parent:WaitForChild("Bestiary"))
local Rig={}
local profiles=require(script.Parent:WaitForChild("FormProfiles"))
local rounded={Eye=true,Nose=true,Paw=true,Leg=true,Thigh=true,Muzzle=true,Mane=true,Tail=true,TailTip=true,Mark=true,Ruff=true,Mask=true,Glint=true,Ear=true,Lining=true}
local headParts={Skull=true,Cheek=true,EyeSocket=true,Forelock=true}
local function piece(m,name,size,cf,color,material)
 local p=Instance.new("Part"); p.Name=name;p.Size=size;p.CastShadow=size.Magnitude>1.6;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=m;return p
end
function Rig.new(species,accent,seed,g)
 local m=Instance.new("Model");m.Name=species
 local d=B.byName[species]
 local f,k=d.form,d.feature
 local genes=g and g.genes or B.genes({seed=seed})
 local stage=g and g.stage or 0
 local scale=(g and g.juvenile and .64 or 1)*d.size*genes.size*(1+.06*stage)
 local base=d.coat:Lerp(genes.shade<0 and Color3.new() or Color3.new(1,1,1),math.abs(genes.shade))
 if g and g.bossName then
  m:SetAttribute("BossName",g.bossName)
  if g.bossName=="Azuron" then base=Color3.fromHex("185AC1");accent=Color3.fromHex("66E7FF")
  elseif g.bossName=="Fenroth" then base=Color3.fromHex("354273");accent=Color3.fromHex("ADF3FF") end
 end
 if g and g.moonlit then accent=Color3.fromHex("BDFBFF");base=Color3.fromHex("6C57C4") end
 if genes.mutation then base=base:Lerp(accent,.55) end
 local dark=base:Lerp(Color3.new(),.42)
 local light=base:Lerp(Color3.new(1,1,1),.48)
 local ivory=Color3.fromHex("FFE4AE")
 local neon=Enum.Material.Neon
 local root=piece(m,"Root",Vector3.one,CFrame.new(),base);root.Transparency=1;m.PrimaryPart=root;root.CanQuery=true;root.Size=Vector3.new(2.8,3,4)*scale
 local parts={}
 m:SetAttribute("Form",f)
 m:SetAttribute("CoatSeed",seed)
 if genes.rank>=4 then base=base:Lerp(accent,.38) end
 if genes.rank>=4 or genes.mutation or (g and (g.moonlit or g.bossName)) then m:SetAttribute("CoatOverride",base) end
 m:SetAttribute("Charm",g and g.charm or nil)
 m:SetAttribute("Stage",stage);m:SetAttribute("Path",g and g.path or nil)
 if not game:GetService("RunService"):IsServer() then
  local carving,items=require(script.Parent.Carving).build(species,scale,m:GetAttribute("CoatOverride"),stage,m:GetAttribute("Path"),m:GetAttribute("Charm"),seed)
  for part,rec in pairs(items) do table.insert(parts,{p=part,cf=rec.cf,g=rec.group}) end
  carving.Parent=m
  return {model=m,root=root,parts=parts,scale=scale,position=Vector3.zero,yaw=0,phase=0}
 end
 local function add(n,s,x,y,z,c,group,rx,ry,rz,mat)
  local cf=CFrame.new(Vector3.new(x,y,z)*scale)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0));local p=piece(m,n,Vector3.new(table.unpack(s))*scale,cf,c,mat);if rounded[n] then p.Shape=Enum.PartType.Ball end;p:SetAttribute("Rest",cf);p:SetAttribute("Group",group or "body");table.insert(parts,{p=p,cf=cf,g=group});return p
 end
 if d.medium=="Water" then
  add("Head",{1.5,1.1,2.1},0,1.8,-.9,base,"head")
  local n=f=="serpent" and 16 or 5
  for j=1,n do
   local t=1-.74*j/n
   add("Scale",{1.4*t,1.2*t,1.14},0,1.8,(j-1)*(n==16 and .78 or .51),j%3==0 and light or base,"coil"..j)
  end
  for _,s in {-1,1} do
   add("Eye",{.18,.24,.25},s*.72,1.94,-1.42,dark,"eyes")
   add("Fin",{f=="ray" and 2.6 or .94,.16,1.3},s*(f=="ray" and 1.92 or 1),1.8,0,light,"wing"..s,0,0,s*12)
  end
  m:SetAttribute("CreatureRig",true);m:SetAttribute("Scale",scale)
  return {model=m,root=root,parts=parts,scale=scale,position=Vector3.zero,yaw=0,phase=0}
 end
 local bird=f=="bird"
 local bug=f=="insect"
 local shell=f=="turtle"
 local flying=bird or bug or f=="dragon"
 local long=f=="lizard" or f=="dragon"
 local short=shell or f=="stout" or f=="rabbit" or f=="pig"
 local h=(shell or f=="lizard") and 1.35 or bug and 2.55 or 2
 local y=h+(bird and 1.38 or long and .32 or shell and .22 or .98)
 local coat={base=base,light=light,dark=dark}
 for _,v in ipairs(profiles[f]) do
  local group=headParts[v[1]] and "head" or nil
  local color=k=="bald" and v[1]=="Skull" and Color3.fromHex("B96054") or coat[v[2]]
  local part=add(v[1],{v[6],v[7],v[8]},v[3],v[4],v[5],color,group,v[9])
  part.Shape=Enum.PartType.Ball
 end
 if bird then
  add("Beak",{.59,.45,k=="bill" and 2.1 or .89},0,y-.14,-2.86,ivory,"head",16)
 elseif not bug then
  local snout=long and 1.7 or (f=="cat" or f=="rabbit") and .46 or .94
  add("Muzzle",{1.12,.6,snout},0,y-.27,-2.42-snout/2,light,"head")
  add("Nose",{.53,.25,.19},0,y-.1,-2.42-snout,dark,"head")
 end

 if k=="mane" or f=="bison" then add("Mane",{2.54,2.48,1.22},0,y-.37,-1.28,dark) end
 if k=="horn" then add("Horn",{.36,1.13,.44},0,y+.44,-3.03,ivory,"head",-18) end
 if k=="moon" or k=="crystal" or k=="sprout" then add("Gem",{.49,.55,.35},0,y+.66,-2.42,accent,"head",0,0,45,neon) end
 if k=="crest" or k=="plume" or k=="crown" then
  for i=1,3 do add("Plume",{.32,.58+i*.16,.31},0,y+.58,-2.3+i*.34,accent,"head",29) end
 end
 for _,side in ipairs({-1,1}) do
  local x=side*.53
  if not (bird or long or shell or bug) then
   local ear=f=="rabbit" and 1.94 or k=="radar" and 1.27 or short and .48 or .83
   add("Ear",{.46,ear,.42},x,y+.49+ear*.44,-1.78,dark,"head",8,0,-side*15)
   add("Lining",{.23,ear*.68,.12},x,y+.49+ear*.44,-2,light,"head",8,0,-side*15)
  end
  if k=="disks" or k=="mask" or k=="bands" or bug then add("Mask",{.7,.69,.18},x,y+.1,-2.51,k=="disks" and ivory or dark,"head") end
  local eye=bug and .52 or k=="eyes" and .41 or .27
  add("Eye",{eye,eye,.14},x,y+.1,-2.61,accent,"head",0,0,0,neon)
  add("Glint",{.095,.1,.07},x-.045,y+.16,-2.69,Color3.new(1,1,1),"head",0,0,0,neon)
  add("Brow",{.53,.14,.19},x,y+.32,-2.54,dark,"head",0,0,side*11)
  if bug or f=="goat" or f=="bison" or k=="horns" or k=="antlers" or k=="crystal" or k=="crown" then
   local angle=k=="wide" and 68 or k=="curl" and 58 or 24
   add("Horn",{bug and .1 or .29,1.64,.27},side*.92,y+.95,-1.73,bug and dark or ivory,"head",22,0,-side*angle)
   if k=="antlers" or k=="curl" or bug then add("Tip",{.21,k=="curl" and .91 or .58,.23},side*1.28,y+(k=="curl" and .21 or 1.52),-1.48,bug and accent or ivory,"head",0,0,side*18) end
  end
  if k=="fangs" or k=="tusks" or k=="blades" then add("Fang",{.19,1.1,.21},side*.58,y-(k=="tusks" and 0 or .64),-2.89,ivory,"head",-12,0,side*14) end
  if flying or k=="hood" then
   for j=1,3 do
    add("Feather",{2.6-j*.25,.19,.84},side*(1.74-j*.12),h+.55,.69*j-1.26,j==3 and accent or j==1 and light or base,"wing"..side,0,-side*14,side*(bug and 34 or 15))
   end
  end
  if k=="ruff" or k=="tufts" or k=="petals" or k=="collar" then
   add("Ruff",{.67,1.13,.87},side*.92,y-.47,-1.53,k=="petals" and accent or dark,"head",0,0,side*30)
  end
  for _,z in ipairs(bird and {.3} or bug and {-.9,.2,1.24} or {-1,1.25}) do
   local group=side..":"..z
   local thick=(bird or bug) and .24 or short and .67 or .49
   local bend=z>0 and -.16 or .13
   add("Thigh",{thick*1.43,h*.74,thick*1.6},side*.65,h*.76,z+bend,base,group,z>0 and 15 or -11)
   add("Leg",{thick*.92,h*.59,thick},side*.68,h*.36,z,bird and ivory or dark,group,z>0 and -13 or 11)
   add("Paw",{thick+.09,.39,thick+.26},side*.68,.2,z-.09,k=="boots" and light or dark,group)
  end
  for j=1,(k=="spots" and 5 or genes.pattern) do
   add("Mark",{.24,k=="spots" and .28 or .58,.23},side*(short and 1.05 or .88),h+.2-(j%2)*.32,j*.37-1,k=="spots" and dark or accent,nil,15)
  end
 end
 if shell or k=="spines" or k=="scutes" or k=="plates" or k=="sail" then
  for j=1,4 do add("Plate",{shell and 1.42 or .41,k=="sail" and 1.6 or .82,.56},0,h+(shell and 1.14 or .89),j*.68-1.53,k=="ice" and accent or light,nil,25) end
 end
 local len=(long or k=="longtail" or k=="streamers") and 2.6 or short and .52 or 1.51
 local width=f=="vulpine" and .94 or .48
 add("Tail",{width,width,len+.65},0,h+.22,1.41+len/2,base,"tail",-12)
 local tip=k=="club" and 1.09 or width*1.15
 add("TailTip",{tip,tip,len*.45},0,h+.38,1.44+len,k=="lantern" and accent or light,"tail",-12,0,0,k=="lantern" and neon or nil)
 for i=1,stage do
  for _,side in ipairs({-1,1}) do
   add("Ascension",{.22,1.22,.45},side*.62,h+1.38,i*.65-1.25,g.path=="Dawn" and Color3.fromHex("FFCE66") or Color3.fromHex("AD87FF"),nil,32,0,-side*37,neon)
  end
 end
 m:SetAttribute("CreatureRig",true);m:SetAttribute("Scale",scale);return {model=m,root=root,parts=parts,scale=scale,position=Vector3.zero,yaw=0,phase=0}
end
function Rig.pose(r,position,yaw,moving,attack,dt)
 local first=not r.initialized;r.initialized=true;r.position=position;r.yaw=yaw
 if r.role=="Water" then position-=Vector3.yAxis*(1.7*r.scale-.24) end
 r.root.CFrame=CFrame.new(position)*CFrame.Angles(0,yaw,0)*CFrame.new(0,1.7*r.scale,0)
 if first then local base=CFrame.new(position)*CFrame.Angles(0,yaw,0);for _,v in ipairs(r.parts) do v.p.CFrame=base*v.cf end end
 r.model:SetAttribute("Moving",moving)
end
return Rig
