-- One editable texture per atlas, shared by all cards. No HTTP or external asset IDs.
local Asset=game:GetService("AssetService")
local Encoding=game:GetService("EncodingService")
local A={}
local cache={}
local names={Journal=0,Bolt=1,Pack=2,Map=3,Heart=4,Rush=5,Crown=6,Leaf=7,Ice=8}
local charms={Bell=0,Sun=1,Prism=2}
local function decode(name,w,h)
 local data
 if name=="Valley" then
  data=require(script.Parent.Valley0)..require(script.Parent.Valley1)..require(script.Parent.Valley2)
 else data=require(script.Parent:WaitForChild(name)) end
 local bytes=Encoding:Base64Decode(buffer.fromstring(data))
 assert(buffer.len(bytes)==w*h*2)
 local rgba=buffer.create(w*h*4)
 for i=0,w*h-1 do
  local v=buffer.readu16(bytes,i*2)
  local r=bit32.rshift(v,11)*255/31
  local g=bit32.extract(v,5,6)*255/63
  local b=bit32.band(v,31)*255/31
  local a=255
  if name=="Symbols" then
   local chroma=math.min(r,b)-g
   a=255*math.clamp((186-chroma)/123,0,1)
   if chroma>60 then r=math.max(0,r-255+a);b=math.max(0,b-255+a) end
  elseif name=="Trinkets" then
   local peak=math.max(r,g,b)
   a=255*math.clamp(math.max(peak-math.min(r,g,b)-18,peak-168)/26,0,1)
  end
  buffer.writeu32(rgba,i*4,bit32.bor(r,bit32.lshift(g,8),bit32.lshift(b,16),bit32.lshift(a,24)))
 end
 local size=Vector2.new(w,h)
 local image=Asset:CreateEditableImage({Size=size})
 if image then image:WritePixelsBuffer(Vector2.zero,size,rgba) end
 return image
end
local function texture(name,w,h)
 if cache[name]==nil then
  local ok,image=pcall(decode,name,w,h)
  cache[name]=ok and image or false
 end
 return cache[name]
end
function A.add(parent,key,pos,size)
 local charm=charms[key]
 local tile=charm or names[key]
 local image
 if key=="Valley" then image=texture("Valley",864,486)
 elseif charm then image=texture("Trinkets",320,320)
 else image=texture("Symbols",336,336) end
 if not image then return end
 local icon=Instance.new("ImageLabel")
 icon.Name="Art_"..key;icon.Position=pos;icon.Size=size;icon.BackgroundTransparency=1
 icon.ImageContent=Content.fromObject(image)
 if tile then
  local count=charm and 2 or 3
  local width=charm and 160 or 112
  icon.ImageRectOffset=Vector2.new(tile%count*width,math.floor(tile/count)*width)
  icon.ImageRectSize=Vector2.new(width,width);icon.ScaleType=Enum.ScaleType.Fit
 else icon.ScaleType=Enum.ScaleType.Crop end
 icon.Parent=parent
 return icon
end
function A.releaseValley()
 if cache.Valley then cache.Valley:Destroy();cache.Valley=nil end
end
return A
