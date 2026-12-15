-- Draw a tiny field stamp once per discovered guide entry. All 180 share one atlas.
local V=Vector2.new
local H=Color3.fromHex
local atlas,done=nil,{}
local ink,ivory,amber=H("10172E"),H("FFF0C8"),H("FFBA53")
local function stamp(d,offset)
 local pixels=buffer.create(40*40*4)
 local coat=d.coat
 local dark=coat:Lerp(ink,.53)
 local mid=coat:Lerp(ivory,.19)
 local light=coat:Lerp(ivory,.58)
 local accent=({H("6CE6DE"),H("FC8864"),amber,H("BB9FFF")})[1+d.id%4]
 local function rect(x,y,w,h,c)
  local rgba=4278190080+math.round(c.R*255)+256*math.round(c.G*255)+65536*math.round(c.B*255)
  for j=math.max(0,y),math.min(39,y+h-1) do
   for i=math.max(0,x),math.min(39,x+w-1) do buffer.writeu32(pixels,(j*40+i)*4,rgba) end
  end
 end
 local function pair(x,y,w,h,c)
  rect(x,y,w,h,c);rect(40-x-w,y,w,h,c)
 end
 local f=d.form
 local fin=f=="ray" or f=="koi" or f=="shark" or f=="serpent"
 local horns=f=="goat" or f=="deer" or f=="dragon" or f=="bison"
 local pointed=f=="vulpine" or f=="cat" or f=="hound" or f=="rabbit"
 local crest=2+d.id%4
 for y=2,37 do
  local a=math.floor(math.sqrt(324-(y-19.5)^2))
  rect(20-a,y,a*2,1,dark:Lerp(ink,y/52))
 end
 if fin then
  for i=0,6 do
   pair(1+i,13+i,3,2+i,ink);pair(2+i,14+i,2,1+i,accent)
  end
  for i=1,8 do rect(21-i,3+i,i+2,3,ink);rect(22-i,4+i,i,2,mid) end
 elseif horns then
  for i=0,9 do
   local x=3+math.floor(i*i/12)
   pair(x,2+i,6,5,ink);pair(x+1,3+i,4,3,i<5 and ivory or amber)
   if f=="deer" and i==4 then pair(9,4,2,6,ivory) end
  end
 elseif pointed then
  local len=f=="rabbit" and 15 or 9+crest
  for i=0,len do
   local x=5+math.floor(i/5)
   local w=math.min(f=="rabbit" and 6 or 11,i+3)
   pair(x,16-len+i,w,4,ink);pair(x+1,17-len+i,w-2,2,i>4 and accent or mid)
  end
 elseif f=="bird" or f=="insect" then
  for i=1,crest do pair(11+i,2+i*2,3,10,i%2==0 and amber or accent) end
  if f=="insect" then pair(7,4,3,11,dark);pair(6,2,5,5,accent) end
 else
  pair(5,8,10,10,ink);pair(7,10,6,6,mid);pair(9,11,4,5,accent)
 end
 local w=f=="bison" and 15 or f=="bird" and 11 or 12+d.id%3
 for y=10,34 do
  local cut=math.max(0,15-y,y-27)
  local a=w-math.floor(cut*1.22)
  rect(20-a,y,a*2,1,ink)
  if y>10 and y<34 then
   rect(21-a,y,2*a-2,1,y<14 and light or y<25 and mid or dark)
   rect(21-a,y,2,1,y<21 and ivory or coat)
  end
 end
 for j=0,crest-1 do
  if d.id%3==1 then pair(10+j,15+j,4,2,dark)
  elseif d.id%3==2 then rect(18-j,12+j,4+j*2,1,accent)
  else pair(12+j,12+j,3,3,light) end
 end
 if f=="insect" then pair(9,17,9,10,ink);pair(10,18,7,7,accent)
 else
  pair(10,19,7,7,ink);pair(11,22,5,3,accent);pair(12,20,3,4,ink)
 end
 pair(11,19,2,2,Color3.new(1,1,1))
 if d.temper>=2 then pair(9,17,5,2,ink);pair(13,18,4,2,ink) end
 if f=="bird" then rect(15,25,10,4,amber);rect(18,29,4,3,ivory)
 elseif f=="pig" then rect(14,25,12,6,H("F09387"));pair(16,27,2,3,ink)
 elseif fin or f=="dragon" or f=="lizard" then
  rect(11,26,18,4,ink);pair(13,26,3,3,ivory);rect(17,29,6,1,accent)
 else
  rect(13,26,14,5,light);rect(17,25,6,3,ink);rect(19,28,2,2,ink)
 end
 atlas:WritePixelsBuffer(offset,V(40,40),pixels)
end
return function(parent,d)
 if atlas==nil then
  local ok,img=pcall(function() return game:GetService("AssetService"):CreateEditableImage({Size=V(600,480)}) end)
  atlas=ok and img or false
 end
 if not atlas then return false end
 local offset=V((d.id-1)%15,math.floor((d.id-1)/15))*40
 if not done[d.id] then stamp(d,offset);done[d.id]=true end
 local a=Instance.new("ImageLabel")
 a.BackgroundTransparency=1;a.Name="Portrait_"..d.name
 a.ImageContent=Content.fromObject(atlas);a.ImageRectOffset=offset;a.ImageRectSize=V(40,40)
 a.ResampleMode=Enum.ResamplerMode.Pixelated;a.ScaleType=Enum.ScaleType.Fit
 a.Size=UDim2.fromScale(.19,.91);a.Position=UDim2.fromScale(.012,.045);a.Parent=parent
 return true
end
