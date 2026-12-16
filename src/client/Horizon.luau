-- Moonrise at Starfall. Rasterize once, then reuse the same artwork in the menus.
local H,V=Color3.fromHex,Vector2.new
local scene
local function paint()
 local w,h=960,540
 local image=game:GetService("AssetService"):CreateEditableImage({Size=V(w,h)})
 if not image then return end
 local rng=Random.new(3671)
 local function line(x,y,u,v,c,alpha)
  image:DrawLine(V(math.clamp(math.floor(x),0,w-1),math.clamp(math.floor(y),0,h-1)),
   V(math.clamp(math.floor(u),0,w-1),math.clamp(math.floor(v),0,h-1)),c,alpha or 0,
   alpha and Enum.ImageCombineType.AlphaBlend or Enum.ImageCombineType.Overwrite)
 end
 local function disk(x,y,r,c,a)
  image:DrawCircle(V(x,y),r,c,a or 0,a and Enum.ImageCombineType.AlphaBlend or Enum.ImageCombineType.Overwrite)
 end
 local sky={H("090F2A"),H("25306C"),H("54528C"),H("E48593"),H("FFDEB1")}
 for y=0,383 do
  local k=y/96
  line(0,y,w-1,y,sky[1+math.floor(k)]:Lerp(sky[2+math.floor(k)],k%1))
 end
 local mint=H("48F4D6")
 for x=0,w-1 do
  local y=101+47*math.sin(x*.011)+62*math.sin(x*.006+.4)
  local depth=46+47*math.abs(math.sin(x*.022)) + rng:NextInteger(0,9)
  for i=0,4 do
   local yy=math.max(0,y-depth*i*.19)
   line(x,yy,x,math.max(0,yy-depth*.19+1),mint,.75+i*.055)
  end
 end
 local star=H("FFF5D0")
 for i=1,465 do
  local x,y=rng:NextInteger(2,957),rng:NextInteger(2,257)
  if i%23==0 then
   line(x,y-3,x,y+3,star,.33);line(x-2,y,x+2,y,star,.33)
  else line(x,y,x,y+1,star,rng:NextNumber(.07,.7)) end
 end
 local x,y=714,197
 for i=9,1,-1 do disk(x,y,115+i*8,H("FFC199"),.946) end
 disk(x,y,120,H("FFE6AD"))
 disk(x,y,118,H("FFF5CC"))
 for j=0,106 do
  local dx=math.sqrt(118^2-j*j)
  line(x-dx,y+j,x+dx,y+j,H("FFAF83"),1-j/130)
 end
 for j=1,44 do
  local u,v=rng:NextInteger(1,942),rng:NextInteger(194,294)
  line(u,v,u+rng:NextInteger(26,125),v,star,rng:NextNumber(.42,.86))
 end
 -- Draw a thin interrupted orbit and four cardinal glints behind the creature.
 for i=0,319 do
  local a=i*math.pi/160
  if i%16<13 then
   local r=i%16==0 and 144 or 139
   line(x+139*math.cos(a),y+139*math.sin(a),x+r*math.cos(a+.018),y+r*math.sin(a+.018),star,.32)
  end
 end
 local lake=380
 for j,pair in ipairs({{"786991","AC8CAB"},{"414E7A","675D8B"},{"253960","395273"},{"132741","233E5D"}}) do
  local col,lit=H(pair[1]),H(pair[2])
  for u=0,w-1 do
   local edge=math.abs(u-x)/242
   local ridge=math.min(1,edge)*(.67+.31*math.sin(u*.026+j*2))
   local v=math.floor(281+j*23-ridge*(198-26*j)+math.noise(u/47,j+.22)*32+math.noise(u/12,j+.6)*8)
   line(u,v,u,lake,col:Lerp(lit,.5+.5*math.sin(u*.026+j*2+.9)))
   if v<218 then line(u,v,u,v+(218-v)*(.23+.08*math.sin(u*.28)),H("D3D4ED")) end
  end
 end
 for v=lake,h-1 do
  local k=(v-lake)/(h-lake)
  line(0,v,w-1,v,H("8681A1"):Lerp(H("091F39"),math.sqrt(k)))
  local center=x+rng:NextInteger(-24,24)
  local span=rng:NextNumber(2,76)*(1-k*.68)
  line(center-span,v,center+span,v,H("FFD19D"),rng:NextNumber(.09,.8))
 end
 for j=1,620 do
  local u,v=rng:NextInteger(0,947),rng:NextInteger(lake,539)
  line(u,v,u+rng:NextInteger(2,36),v,mint,.84)
 end
 local function fir(u,v,size,col)
  line(u,v-size,u,v,col)
  for i=1,math.floor(size*.84),2 do
   local span=i*.24*(1-(i%11)*.044)
   line(u-span,v-size+i,u+span,v-size+i,col)
   line(u-span,v-size+i+1,u+span,v-size+i+1,col)
  end
 end
 for j=1,3 do
  local color=H(({"152E47","0E203A","080F25"})[j])
  for u=0,w-1 do
   local k=math.abs(u-x)/240
   local v=math.floor(422+j*63-k*(112-13*j)+math.noise(u/47,j+.16)*21)
   if v<540 then
    line(u,v,u,539,color)
    if u%8==0 then fir(u,v+6,rng:NextInteger(10,18*j+6)*math.min(1,k),color) end
   end
  end
 end
 for _,i in {0,1,2,3} do fir(953-i*15,525,232-i*46,H("091328")) end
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
