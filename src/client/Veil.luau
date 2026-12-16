-- Client-only shadow seals. All participants sample the same server clock.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local player=game.Players.LocalPlayer
local cyan=Color3.fromHex("7EF9FF")
local iris=Color3.fromHex("9461FF")
local ink=Color3.fromHex("100A26")
local white=Color3.new(1,1,1)
local folder=Instance.new("Folder",workspace)
folder.Name="VeilEffects"
local Veil={}
local Fx=require(script.Parent.Resonance)
local function anchor(cf,life)
 local p=Instance.new("Part")
 p.Name="Seal";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
 p.CastShadow=false;p.Transparency=1;p.Size=Vector3.one*.08;p.CFrame=cf
 p.Parent=folder;Debris:AddItem(p,life)
 return p
end
local function tween(p,t,props,delay)
 Tween:Create(p,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,delay or 0),props):Play()
end
local function mark(parent,x,y,w,h,color,angle)
 local f=Instance.new("Frame")
 f.BorderSizePixel=0;f.BackgroundColor3=color;f.AnchorPoint=Vector2.one*.5
 f.Size=UDim2.fromScale(w,h);f.Position=UDim2.fromScale(x,y);f.Rotation=angle or 0;f.Parent=parent
 return f
end
local function ring(parent,r,color,width)
 local f=mark(parent,.5,.5,r,r,color)
 f.BackgroundTransparency=1
 Instance.new("UICorner",f).CornerRadius=UDim.new(.5,0)
 local stroke=Instance.new("UIStroke",f)
 stroke.Color=color;stroke.Thickness=width
 return f
end
local function band(parent,count,r,color)
 local f=mark(parent,.5,.5,1,1,color)
 f.BackgroundTransparency=1
 for i=1,count do
  local angle=i*math.pi*2/count
  local x,y=.5+math.cos(angle)*r,.5+math.sin(angle)*r
  local deg=math.deg(angle)
  if i%3==0 then
   mark(f,x,y,.044,.044,color,deg+45)
   mark(f,x,y,.026,.026,ink,deg+45)
   mark(f,x,y,.078,.006,color,deg)
  else
   mark(f,x,y,.009,.051,color,deg+24)
  end
 end
 return f
end
function Veil.open(pos,sc,color,element,rare)
 local iris=rare and Color3.fromHex("FFD469") or color:Lerp(iris,.43)
 local cyan=color:Lerp(white,.46)
 local small=player:GetAttribute("ReducedFX")
 local radius=math.clamp(3.5*sc,2.6,8)
 -- Non-queryable decorative disks sit above the road. Lift only the artwork
 -- where the circle overlaps them, leaving gameplay and creature roots alone.
 local scenery=workspace:FindFirstChild("BeastboundScenery")
 if scenery then
  for _,name in {"Plaza","Seal border","Seal"} do
   local disk=scenery:FindFirstChild(name)
   if disk and disk:IsA("BasePart") then
    local delta=(disk.Position-pos)*V(1,0,1)
    if delta.Magnitude<=radius+disk.Size.Z*.5 then
     pos=pos+Vector3.yAxis*math.max(0,disk.Position.Y+disk.Size.X*.5-pos.Y)
    end
   end
  end
 end
 Fx.arrive(pos+Vector3.yAxis*.12,sc,color,element,rare)
 local p=anchor(C(pos+Vector3.yAxis*.12),2)
 local ui=Instance.new("SurfaceGui")
 ui.Face=Enum.NormalId.Top;ui.CanvasSize=Vector2.one*512;ui.LightInfluence=0;ui.Brightness=1.8
 ui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;ui.Parent=p
 local disk=mark(ui,.5,.5,.94,.94,ink)
 Instance.new("UICorner",disk).CornerRadius=UDim.new(.5,0)
 ring(ui,.94,iris,5);ring(ui,.91,cyan,1.7);ring(ui,.72,color,2)
 local outer=band(ui,small and 12 or 36,.41,cyan)
 local inner=band(ui,12,.31,iris)
 for i=0,2 do
  local square=mark(inner,.5,.5,.405,.405,iris,i*30)
  square.BackgroundTransparency=1
  local outline=Instance.new("UIStroke",square)
  outline.Color=i==0 and color or iris;outline.Thickness=2
 end
 ring(ui,.25,cyan,3)
 local smoke=Instance.new("ParticleEmitter",p)
 smoke.Enabled=false;smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
 smoke.Color=ColorSequence.new(ink,iris);smoke.Speed=NumberRange.new(2,6)
 smoke.Lifetime=NumberRange.new(.42,.84);smoke.SpreadAngle=Vector2.new(42,42)
 smoke.Size=NumberSequence.new(radius*.56,radius*.94)
 smoke.Transparency=NumberSequence.new(.28,1);smoke.RotSpeed=NumberRange.new(-90,90)
 smoke:Emit(small and 3 or 14)
 local shafts={}
 if not small then
  for i=1,5 do
   local a=i*2.39996
   local rod=anchor(C(pos+V(math.cos(a),0,math.sin(a))*radius*.74),1.7)
   rod.Material=Enum.Material.Neon;rod.Color=i%2==0 and cyan or iris
   shafts[i]=rod
  end
 end
 return function(t)
  if not p.Parent then return end
  if t>=1.6 then p:Destroy();for _,rod in shafts do rod:Destroy() end;return end
  local k=math.min(1,math.max(0,t)/.34,math.max(0,1.6-t)/.36)
  local size=math.max(.02,2*radius*k*(2-k))
  p.Size=V(size,.04,size)
  outer.Rotation=t*58;inner.Rotation=-t*108
  for i,rod in shafts do
   local phase=math.clamp((t-.2-.043*i)/.76,0,1)
   local h=math.max(.02,math.sin(phase*math.pi)*radius*(.57+i%4*.42))
   rod.Transparency=.2+.8*math.abs(phase*2-1)
   rod.Size=V(.024,h,.024)
   rod.CFrame=C(rod.Position.X,pos.Y+h*.5+phase^3*radius,rod.Position.Z)
  end
 end
end
-- A tapered crescent with an independently fading hot edge.
function Veil.cut(cf,color,length,life)
 if #folder:GetChildren()>90 then return end
 local p=anchor(cf,life+.08)
 local left=Instance.new("Attachment",p)
 local right=Instance.new("Attachment",p)
 left.CFrame=C(-length*.5,0,0)*A(0,1.23,0)
 right.CFrame=C(length*.5,0,0)*A(0,-1.23,0)
 for i=1,2 do
  local b=Instance.new("Beam")
  b.Attachment0=left;b.Attachment1=right;b.FaceCamera=true;b.Segments=16
  b.CurveSize0=length*.43;b.CurveSize1=length*.43
  b.Width0=length*(i==1 and .128 or .039);b.Width1=.012
  b.LightEmission=.9;b.LightInfluence=0;b.Color=ColorSequence.new(i==1 and color or white)
  b.Transparency=NumberSequence.new(i==1 and .26 or .03,.76);b.Parent=p
  tween(b,life,{Width0=0,Width1=0})
 end
 tween(p,life,{CFrame=cf*C(0,.24,-length*.19)*A(0,.38,0)})
end
function Veil.motion(r,m,age,wind,action,elapsed,reaction,color)
 local small=player:GetAttribute("ReducedFX")
 local sc=r.scale
 local cf=r.cf
 local stamp=m:GetAttribute("AttackAt")
 if (action=="Bite" or action=="Cast" or action=="Ultimate") and stamp and stamp~=r.slash and wind>0 and age>=wind-.085 and age<wind+.16 then
  r.slash=stamp
  local kind=action=="Cast" and m:GetAttribute("CastKind")
  if kind=="heal" or kind=="cleanse" or kind=="energy" or kind=="shield" or kind=="reflect" then
   local tint=kind=="heal" and Color3.fromHex("6EFFAF") or cyan
   for i=1,small and 1 or 3 do
    local arc=cf*C(0,(i-2)*.54*sc,0)*A(0,i*2.094,0)
    Veil.cut(arc,tint,4*sc,.45)
    local mote=anchor(arc*C(0,-sc,-1.2*sc),.64)
    mote.Shape=Enum.PartType.Ball;mote.Material=Enum.Material.Neon;mote.Color=tint
    mote.Size=Vector3.one*.28;mote.Transparency=.1
    tween(mote,.56,{Position=mote.Position+Vector3.yAxis*3*sc,Transparency=1})
   end
   return
  end
  local power=action=="Bear" or action=="Ultimate"
  Veil.cut(cf*C(0,0,-1.25*sc)*A(0,0,power and .08 or -.54),color,(power and 7 or 5)*sc,.24)
  if not small and action~="Bite" then Veil.cut(cf*C(0,.36,-sc)*A(0,0,.74),color,4.5*sc,.32) end
 end
 local at=m:GetAttribute("ReactAt")
 if at and at~=r.echo and elapsed>=0 and elapsed<.32 then
  r.echo=at
  if reaction=="Dodge" then
   for i=1,small and 1 or 3 do
    Veil.cut(cf*C(0,(i-2)*.54*sc,.18*i)*A(0,0,.08*i),i==2 and cyan or iris,4*sc,.16+.07*i)
   end
  elseif reaction=="Guard" or reaction=="Counter" then
   Veil.cut(cf*A(0,0,math.pi*.5),reaction=="Guard" and cyan or color,5*sc,.42)
  end
 end
end
return Veil
