-- Derive painted relief from the same elevation, trail and river fields as Landscape.
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local n=448
local palette={"87BC69","408460","308F80","849DAE","D09960","DFAD58","AD6851"}
for i,s in ipairs(palette) do palette[i]=Color3.fromHex(s) end
local sand,rock,ice,road,river,deep=Color3.fromHex("FAD18A"),Color3.fromHex("A6826C"),Color3.fromHex("DBF4FF"),Color3.fromHex("FFE3A0"),Color3.fromHex("49DCD4"),Color3.fromHex("12699E")
local function build()
 local size=Vector2.new(n,n)
 local image=game:GetService("AssetService"):CreateEditableImage({Size=size})
 if not image then return end
 local pixels=buffer.create(n*n*4)
 local above={}
 for j=0,n-1 do
  local left
  for i=0,n-1 do
   local x,z=(i+.5)*3200/n-1600,(j+.5)*4000/n-2000
   local h,water,path=A.sample(x,z)
   local noise=math.noise(x/48,z/48,.9)
   local zone=A.region(x+noise*137+math.sin(z/209)*64,z+noise*115+math.sin(x/173)*71)
   local slope=math.clamp(((left or h)+(above[i] or h)-2*h)*.027,-.35,.24)
   local light=1+slope+noise*.16+math.noise(x*.19,z*.19)*.021
   local color=palette[zone]
   if h>44 then color=color:Lerp(zone==4 and ice or rock,math.clamp((h-44)/63,0,1)) end
   if water<0 then color=river:Lerp(deep,math.min(-water/22,.9));light=1+noise*.13
   elseif water<5 then color=sand
   elseif path then color=road;light=.94
   elseif h>8 and h%18<1.2 then light*=.83 end
   if (i%56==0 or j%56==0) then light*=1.07 end
   local k=(j*n+i)*4
   buffer.writeu8(pixels,k,math.min(255,color.R*light*255))
   buffer.writeu8(pixels,k+1,math.min(255,color.G*light*255))
   buffer.writeu8(pixels,k+2,math.min(255,color.B*light*255))
   buffer.writeu8(pixels,k+3,255)
   above[i]=h;left=h
  end
  if j%10==9 then task.wait() end
 end
 image:WritePixelsBuffer(Vector2.zero,size,pixels)
 return image
end
local module={}
function module.paint(a,b)
 local ok,image=pcall(build)
 if not ok or not image then return end
 module.texture=image
 for _,host in {a,b} do
  host.ImageContent=Content.fromObject(image)
  local layer=host:FindFirstChild("Relief")
  if layer then
   layer.BackgroundTransparency=1
   for _,v in layer:GetChildren() do
    if v.Name=="Land" or v.Name=="Contour" then v:Destroy() end
   end
  end
 end
end
return module
