-- Blender assembly records live on the client. Only the original hit box is selectable.
local data=require(script.Parent:WaitForChild("Voxels"))
local frontier=require(script.Parent:WaitForChild("FrontierParts"))
local Carving={}
function Carving.build(species,scale,base,stage,path,charm,seed)
 local library=data.species[species] and data or frontier
 local record=library.species[species]
 if not record then return end
 local model=Instance.new("Model")
 model.Name=species.." • Close"
 local palette={}
 for i,h in ipairs(record[1]) do
  local c=Color3.fromHex(h)
  if i<=3 and base then c=c:Lerp(base,i==1 and .82 or .46) end
  palette[i]=c
 end
 local rng=Random.new(seed or 1)
 local hue,sat,val=palette[1]:ToHSV()
 local hueShift=rng:NextNumber(-.048,.048)
 local shade=rng:NextNumber(.91,1.08)
 for i=1,3 do
  local h,s,v=palette[i]:ToHSV()
  palette[i]=Color3.fromHSV((h+hueShift)%1,s,math.min(1,v*shade))
 end
 local mark=Color3.fromHSV((hue+.085+hueShift)%1,math.clamp(sat,.25,.72),math.clamp(val+.2,.64,1))
 local pattern=rng:NextInteger(1,3)
 local span=rng:NextNumber(.91,1.14)
 local crest=rng:NextNumber(.87,1.22)
 local pieces={}
 local function add(group,color,x,y,z,w,h,d,rx,ry,rz,glow)
  local p=Instance.new("Part")
  p.Name=group;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.Size=Vector3.new(w,h,d)*scale
  p.CastShadow=p.Size.Magnitude>2.25
  p.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
  p.Color=color
  local cf=CFrame.new(x*scale,y*scale,z*scale)*CFrame.Angles(math.rad(rx),math.rad(ry),math.rad(rz))
  p.CFrame=cf;p.Parent=model
  pieces[p]={cf=cf,group=group}
 end
 for _,id in ipairs(record[2]) do
  local b=library.parts[id]
  local group,color=b[1],palette[b[2]+1]
  local wing=group:sub(1,4)=="wing"
  local spine=group:sub(1,4)=="coil"
  if (wing or spine or group=="tail" or group=="body") and b[2]<3 then
   local band=math.floor(math.abs(b[3])*2+b[5]*2+pattern)
   if (pattern==1 and band%4==0) or (pattern==2 and b[4]>2.6 and b[8]<1.5) or
    (pattern==3 and (wing or spine) and band%3==1) then color=color:Lerp(mark,.56) end
  end
  if group=="head" and (b[2]==7 or b[2]==6) and b[4]>2.25 then
   -- Preserve the root of the crest as its tips grow.
   add(group,color:Lerp(mark,.3),b[3],b[4]+(crest-1)*b[7]*.5,b[5],b[6],b[7]*crest,b[8],b[9],b[10],b[11])
  elseif wing then
   add(group,color,b[3]*span,b[4],b[5],b[6]*span,b[7],b[8],b[9],b[10],b[11])
  else add(group,color,table.unpack(b,3)) end
 end
 if base then
  for _,side in {-1,1} do
   for j=1,3 do add("body",palette[7],side*.66,2.97-j*.08,j*.49-.8,.24,.89-j*.12,.29,28,0,-side*32,true) end
  end
 end
 for j=1,stage or 0 do
  for _,s in ipairs({-1,1}) do
   add("body",Color3.fromHex(path=="Dawn" and "FFCE66" or "AD87FF"),s*.86,3.23,j*.65-1.25,.25,1.35,.49,32,0,-s*37,true)
  end
 end
 require(script.Parent.Charms)(model,charm,.24*scale,CFrame.new(0,1.85*scale,-2.32*scale),pieces)
 return model,pieces
end
return Carving
