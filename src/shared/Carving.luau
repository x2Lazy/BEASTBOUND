-- Blender assembly records live on the client. Only the original hit box is selectable.
local data=require(script.Parent:WaitForChild("Voxels"))
local frontier=require(script.Parent:WaitForChild("FrontierParts"))
local Carving={}
function Carving.build(species,scale,base,stage,path,charm)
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
  add(b[1],palette[b[2]+1],table.unpack(b,3))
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
