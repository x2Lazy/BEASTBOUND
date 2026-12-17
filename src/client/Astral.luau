-- One painted atlas per client. UV-independent layers counter-rotate in screen space.
local H,V,U=Color3.fromHex,Vector2.new,UDim2.fromScale
local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local A={}
local cos,sin,tau=math.cos,math.sin,2*math.pi
local ink,violet,blue,rose,ice,white=H("10062E"),H("7521EB"),H("4561FF"),H("F276FF"),H("A1EBFF"),H("FFF8FF")
local cache={}
local function paint(key)
 local n=key=="rim" and 512 or 256
 local img=game:GetService("AssetService"):CreateEditableImage({Size=V(n,n)})
 assert(img)
 local z=n/2
 local blend=Enum.ImageCombineType.AlphaBlend
 local function pt(a,r) return V(z+cos(a)*r,z+sin(a)*r) end
 local function line(a,b,c,t) img:DrawLine(a,b,c,t or 0,blend) end
 local function dot(p,r,c,t) img:DrawCircle(p,r,c,t or 0,blend) end
 local function ring(r,c,t,count,sweep,phase)
  local old=pt(phase or 0,r)
  for j=1,count do
   local q=pt((phase or 0)+(sweep or tau)*j/count,r)
   line(old,q,c,t);old=q
  end
 end
 local rng=Random.new(7686)
 if key=="rim" then
  for j=1,4 do
   for i=1,8 do
    local a=i*tau/8+j*.11
    ring(166+j*7,j%2==1 and ice or rose,.13,24,.67,a)
   end
   ring(125+j*5,white,.37,6,nil,j*.19)
  end
  for _,r in {68,78,129,163,201,209,222} do ring(r,white,.12,200) end
  for j=1,192 do
   local a=j*tau/192
   line(pt(a,193),pt(a,j%8==0 and 234 or j%2==0 and 215 or 201),j%3==0 and ice or rose,.13)
   if j%8==0 then
    for _,s in {-1,1} do
     local q=pt(a+s*.047,207)
     line(pt(a,244),q,white);line(q,pt(a,190),ice)
     line(pt(a,174),pt(a+s*.09,144),rose)
    end
    dot(pt(a,207),3,white)
   end
  end
 elseif key=="storm" then
  for _,s in {-1,1} do
   local a=V(128,128)
   for j=1,21 do
    local b=V(128+s*(j*2+rng:NextNumber(-15,15)),128+j*5.3*s)
    for k=-4,4 do
     local v=V(k,0);line(a+v,b+v,k==0 and white or s==1 and rose or ice,math.abs(k)*.218)
    end
    if j%3==0 then line(a,a+V(s*23,-s*12),ice,.23) end
    a=b
   end
  end
  for j=1,2 do
   local a=V(128,128)
   for i=1,15 do
    local b=V(128+(-1)^j*i*6.7,128+18*sin(i*.76)+rng:NextNumber(-9,9))
    for g=4,1,-1 do dot(b,g,rose,.77) end
    line(a,b,white);a=b
   end
  end
  for i=1,145 do
   local p=pt(rng:NextNumber()*tau,rng:NextNumber(28,121))
   line(p,p+V(0,i%5),white,.2)
  end
 else
  for i=126,82,-2 do dot(V(z,z),i,i>109 and blue or violet,.916) end
  dot(V(z,z),95,ink,.1)
  for i=89,37,-2 do dot(V(z,z),i,i>63 and blue or violet,.962) end
  for i=1,450 do
   local a=rng:NextNumber()*tau
   local r=rng:NextNumber(37,117)
   line(pt(a,r),pt(a+.13,r*.84),i%2==0 and blue or rose,.71)
  end
  for j=1,30 do
   local a=j*tau/30
   for u=-5,5 do
    line(pt(a,86),pt(a+.005*u,62),j%2==0 and rose or ice,.27+.12*math.abs(u))
   end
  end
  for i=1,19 do ring(90+i,i==9 and white or i<10 and rose or blue,math.min(.95,math.abs(i-9)*.115),120) end
  for i=1,70 do
   local a=i*tau/70
   line(pt(a,31),pt(a,rng:NextNumber(47,96)),i%3==0 and rose or ice,.35)
  end
  for i=56,8,-2 do dot(V(z,z),i,i>26 and violet or rose,.79) end
  for i=1,4 do ring(23+i*2,white,.1,5,nil,i*.4) end
  for j=1,8 do line(pt(j*tau/8,0),pt(j*tau/8,j%2==0 and 53 or 22),white) end
  for r=18,6,-1 do dot(V(z,z),r,white,.83) end
  dot(V(z,z),7,white)
 end
 return Content.fromObject(img)
end
local function texture(k)
 if cache[k]==nil then
  local ok,res=pcall(paint,k)
  cache[k]=ok and res or false
 end
 return cache[k]
end
function A.art(parent,key,x,y,w,opacity)
 local data=texture(key)
 if not data then return end
 local l=Instance.new("ImageLabel")
 l.Name=key;l.ImageContent=data;l.BackgroundTransparency=1;l.AnchorPoint=V(.5,.5)
 l.Position=U(x,y);l.Size=U(w,w);l.ImageTransparency=1-opacity;l.Parent=parent
 return l
end
local active=0
function A.portal(pos,size,life,reverse,tint)
 local cam=workspace.CurrentCamera
 if not cam or player:GetAttribute("ReducedFX") or active>=3 or (pos-cam.CFrame.Position).Magnitude>90 or not texture("disc") then return end
 local root=Instance.new("Part")
 root.Name="AstralGate";root.Anchored=true;root.CanTouch=false;root.CanCollide=false;root.CanQuery=false
 root.Size=Vector3.one*.1;root.Transparency=1;root.Position=pos;root.Parent=workspace
 local b=Instance.new("BillboardGui",root)
 b.LightInfluence=0;b.Brightness=2.65;b.Size=U(.1,.1);b.ClipsDescendants=false
 local list={}
 local function layer(key,w,rate,alpha,sat)
  local l=A.art(b,key,.5,.5,w,alpha)
  if not l then return end
  if tint and key=="rim" then l.ImageColor3=tint:Lerp(white,.55) end
  table.insert(list,{l,rate,alpha,sat})
 end
 layer("disc",.89,-27,1);layer("rim",.79,48,1);layer("rim",.49,-61,.92);layer("storm",.99,-95,1)
 layer("storm",.89,47,.76)
 for j=1,4 do layer("disc",.209,70,1,j);layer("rim",.251,-90,1,j) end
 local start=os.clock()
 active+=1
 local job
 job=Run.RenderStepped:Connect(function()
  local t=(os.clock()-start)/life
  if t>=1 or not root.Parent then job:Disconnect();root:Destroy();active-=1;return end
  if reverse then t=1-t end
  local fade=math.min(1,t*6,(1-t)*3.6)
  local s=size*(1-(1-fade)^3)*(.99+.019*sin(t*24))
  b.Size=U(s,s)
  for _,entry in list do
   local l,rate,alpha,j=table.unpack(entry)
   l.Rotation=t*rate
   l.ImageTransparency=1-alpha*fade
   if j then
    local a=t*1.43+j*tau/4
    local r=.448*fade
    l.Position=U(.5+r*cos(a),.5+r*sin(a))
   end
  end
 end)
end
return A
