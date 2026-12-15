-- Shared screen print, drawn once. Layers use different scales of ridgeline noise.
local H,V=Color3.fromHex,Vector2.new
local scene
local function paint()
 local w,h=896,512
 local image=game:GetService("AssetService"):CreateEditableImage({Size=V(w,h)})
 if not image then return end
 local function line(x,y,a,b,c)
  image:DrawLine(V(x,y),V(a,b),c,0,Enum.ImageCombineType.Overwrite)
 end
 local rng=Random.new(727)
 local sky={H("131933"),H("45447A"),H("C47586"),H("FFD394"),H("83527B")}
 for y=0,h-1 do
  local k=y/h*4
  line(0,y,w-1,y,sky[1+math.floor(k)]:Lerp(sky[2+math.floor(k)],k%1))
 end
 for i=1,180 do
  local x,y=rng:NextInteger(1,894),rng:NextInteger(1,190)
  line(x,y,x,y+i%2,H("FFE5BA"))
 end
 for y=-124,124 do
  local dx=math.floor(math.sqrt(124^2-y^2))
  line(660-dx,216+y,660+dx,216+y,H("FFF1BC"):Lerp(H("FFAB69"),(124+y)/248))
 end
 for i=1,33 do
  local x,y=rng:NextInteger(10,865),rng:NextInteger(217,306)
  line(x,y,math.min(895,x+rng:NextInteger(12,90)),y,H("FFCE93"))
 end
 for j,hex in {"8F597A","604776","39395D","212A47","101D32","0B1427"} do
  local color=H(hex)
  for x=0,w-1 do
   local y=math.floor(math.clamp(195+j*53-100*math.abs(math.sin(x*.006+j*.3))+math.noise(x/84,j+.36)*110+math.noise(x/20,j+.21)*21,60,511))
   line(x,y,x,511,color)
   if j>2 and x%4==0 then
    local ht=rng:NextInteger(5,7*j)
    for a=1,ht do
     local dx=math.floor(a*.19*(1-(a%5)*.09))
     line(math.max(0,x-dx),y-ht+a,math.min(895,x+dx),y-ht+a,color)
    end
   end
  end
 end
 return image
end
return function(parent,opacity)
 if scene==nil then local ok,v=pcall(paint);scene=ok and v or false end
 if not scene then return end
 local layer=Instance.new("ImageLabel")
 layer.Name="Afterglow";layer.Size=UDim2.fromScale(1,1)
 layer.BackgroundTransparency=1;layer.ImageTransparency=opacity;layer.ImageContent=Content.fromObject(scene)
 if parent.Name=="Overlay" then
  local top=game:GetService("GuiService"):GetGuiInset().Y
  layer.Position=UDim2.fromOffset(0,-top)
  layer.Size=UDim2.new(1,0,1,top)
 end
 layer.Parent=parent
 return layer
end
