local Rig={}
local function piece(m,name,size,cf,color,material)
 local p=Instance.new("Part"); p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=m;return p
end
function Rig.new(species,accent,seed)
 local rng=Random.new(seed);local m=Instance.new("Model");m.Name=species
 local scale=species=="Bear" and 1.35 or species=="Fox" and .78 or 1
 local base=species=="Bear" and Color3.fromRGB(105,75,57) or species=="Fox" and Color3.fromRGB(185,89,39) or Color3.fromRGB(91,105,121)
 base=base:Lerp(Color3.fromRGB(35,40,48),rng:NextNumber(0,.35));local dark=base:Lerp(Color3.new(0,0,0),.35);local light=base:Lerp(Color3.new(1,1,1),.42)
 local root=piece(m,"Root",Vector3.one,CFrame.new(),base);root.Transparency=1;m.PrimaryPart=root;root.CanQuery=true;root.Size=Vector3.new(2.8,3,4)*scale
 local parts={}
 local function add(n,s,x,y,z,c,group,rx,ry,rz,mat)
  local cf=CFrame.new(Vector3.new(x,y,z)*scale)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0));local p=piece(m,n,Vector3.new(table.unpack(s))*scale,cf,c,mat);p:SetAttribute("Rest",cf);p:SetAttribute("Group",group or "body");table.insert(parts,{p=p,cf=cf,g=group});return p
 end
 add("Chest",{2.05,1.65,1.65},0,2.05,-.75,base);add("Ribcage",{1.8,1.4,2.2},0,2,.5,base);add("Haunch",{1.95,1.5,1.1},0,1.95,1.35,dark);add("Back",{1.55,.35,2.5},0,2.83,.15,dark);add("Underbelly",{1.45,.45,2.4},0,1.35,.15,light)
 add("Neck",{1.45,1.55,1.1},0,2.55,-1.35,base,nil,-18);add("Skull",{1.65,1.25,1.35},0,3.02,-1.85,base,"head");add("Muzzle",{1.12,.65,1.05},0,2.77,-2.75,light,"head");add("Jaw",{.95,.24,.95},0,2.39,-2.7,dark,"head");add("Nose",{.62,.34,.23},0,2.92,-3.29,dark,"head")
 for _,side in ipairs({-1,1}) do
  add("Ear",{.42,species=="Bear" and .42 or .85,.42},side*.62,3.83,-1.7,dark,"head",0,0,side*-12);add("InnerEar",{.24,.38,.08},side*.62,3.85,-1.94,light,"head")
  add("Brow",{.55,.19,.18},side*.52,3.28,-2.52,dark,"head",0,0,side*12);add("Eye",{.28,.18,.08},side*.52,3.12,-2.59,accent,"head",0,0,0,Enum.Material.Neon)
  add("Cheek",{.42,.55,.85},side*.79,2.72,-1.95,light,"head",0,0,side*12)
  for _,z in ipairs({-1,1.25}) do
   local g=tostring(side)..":"..tostring(z);local x=side*.72
   add("UpperLeg",{.65,.95,.72},x,1.37,z,base,g);add("LowerLeg",{.43,.78,.48},x,.65,z+.12,dark,g);add("Paw",{.65,.32,.82},x,.18,z-.08,light,g)
   for k=-1,1 do add("Claw",{.11,.12,.24},x+k*.18,.13,z-.52,dark,g) end
  end
  for i=1,3 do add("FlankMark",{.07,.24,.43},side*.92,2.2-i*.19,.2+i*.32,accent,nil,0,0,side*20,Enum.Material.Neon) end
 end
 for _,side in ipairs({-1,1}) do
  add("Ruff",{.48,.82,1.1},side*.83,2.55,-1.15,dark,nil,-18,0,side*22)
  add("ShoulderFur",{.4,.72,.8},side*.98,2.05,-.65,base,nil,15,0,side*15)
  add("Fang",{.12,.25,.14},side*.39,2.48,-3.04,Color3.fromRGB(235,226,205),"head")
 end
 local length=species=="Bear" and .55 or species=="Fox" and 1.6 or 1.1
 add("TailBase",{.55,.55,length},0,2.2,1.95+length/2,base,"tail",-22);add("TailTip",{.43,.43,length*.7},0,2.5,1.95+length*1.3,light,"tail",-22)
 m:SetAttribute("CreatureRig",true);m:SetAttribute("Scale",scale);return {model=m,root=root,parts=parts,scale=scale,position=Vector3.zero,yaw=0,phase=0}
end
function Rig.pose(r,position,yaw,moving,attack,dt)
 local first=not r.initialized;r.initialized=true;r.position=position;r.yaw=yaw
 r.root.CFrame=CFrame.new(position)*CFrame.Angles(0,yaw,0)*CFrame.new(0,1.7*r.scale,0)
 if first then local base=CFrame.new(position)*CFrame.Angles(0,yaw,0);for _,v in ipairs(r.parts) do v.p.CFrame=base*v.cf end end
 r.model:SetAttribute("Moving",moving)
end
return Rig
