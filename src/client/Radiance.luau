-- Camera-local staging. A single envelope handles concurrent casts without stacking exposure.
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Player=game.Players.LocalPlayer
local Debris=game:GetService("Debris")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Y=Vector3.yAxis
local white=Color3.fromHex("FFF7E7")
local tau=math.pi*2
local R={}
local layer=Instance.new("Folder",workspace);layer.Name="Lightwork"
local grade=Instance.new("ColorCorrectionEffect")
grade.Name="Twilight";grade.Enabled=false;grade.Parent=Lighting
local focus=Instance.new("DepthOfFieldEffect")
focus.Name="Far scenery";focus.NearIntensity=0;focus.FarIntensity=.23;focus.Enabled=false;focus.Parent=Lighting
local jobs={}
local exposure,energy,range,untilTime=0,0,30,0
local function low() return Player:GetAttribute("ReducedFX") end
local function allowed(pos)
 local cam=workspace.CurrentCamera
 if not cam or low() or #jobs>=36 then return false end
 local d=pos-cam.CFrame.Position
 return d.Magnitude<110 and d:Dot(cam.CFrame.LookVector)>0
end
local function stage(pos,strength,t)
 local cam=workspace.CurrentCamera
 if not cam or Player:GetAttribute("StillUI") or low() then return end
 local delta=pos-cam.CFrame.Position
 if delta.Magnitude>48 or delta:Dot(cam.CFrame.LookVector)<0 then return end
 if os.clock()>=untilTime or strength>=energy then
  energy=strength;range=delta.Magnitude;untilTime=os.clock()+t
 end
end
local function anchor(pos,life)
 local p=Instance.new("Part")
 p.Name="Emitter";p.Transparency=1;p.Size=V(.03,.03,.03);p.Position=pos
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Parent=layer;Debris:AddItem(p,life+.25)
 return p
end
local function animate(root,life,fn)
 fn(0)
 table.insert(jobs,{part=root,start=os.clock(),duration=life,step=fn})
end
Run.Heartbeat:Connect(function(dt)
 local now=os.clock()
 for i=#jobs,1,-1 do
  local j=jobs[i]
  local u=(now-j.start)/j.duration
  if u>=1 or not j.part.Parent or low() then
   j.part:Destroy();table.remove(jobs,i)
  else j.step(u) end
 end
 local want=now<untilTime and not low() and not Player:GetAttribute("StillUI") and energy or 0
 if want==0 and exposure==0 then return end
 exposure+=(want-exposure)*(1-math.exp(-dt*(want>exposure and 10 or 5)))
 if exposure<.004 and want==0 then exposure=0 end
 grade.Enabled=exposure>0;focus.Enabled=exposure>0
 grade.Brightness=-.086*exposure;grade.Contrast=.13*exposure;grade.Saturation=-.17*exposure
 grade.TintColor=Color3.new(1-.13*exposure,1-.075*exposure,1)
 focus.FocusDistance=range;focus.InFocusRadius=math.max(14,range*.56)
 focus.FarIntensity=.23*exposure
end)
local function point(p,pos)
 local a=Instance.new("Attachment",p);a.Position=pos;return a
end
local function arc(p,a,b,c,width,tail)
 local beam=Instance.new("Beam")
 beam.Attachment0=a;beam.Attachment1=b;beam.Width0=width;beam.Width1=tail or width
 beam.FaceCamera=true;beam.Segments=12;beam.LightEmission=.88;beam.LightInfluence=0
 beam.Color=ColorSequence.new(c);beam.Parent=p
 return beam
end
-- Four cubic spans with tangents along the circumference. The local XY plane
-- can be oriented around a beam or laid flat on the ground.
local function circle(p,c)
 local points,beams={},{}
 for i=1,4 do points[i]=point(p,Vector3.zero) end
 for i=1,4 do beams[i]=arc(p,points[i],points[i%4+1],c,.01) end
 return function(cf,r,w,split)
  for i,b in ipairs(beams) do
   points[i].CFrame=cf*A(0,0,i*math.pi*.5)*C(r,0,0)*A(0,0,math.pi*.5)
   b.CurveSize0=.552285*r;b.CurveSize1=.552285*r
   b.Width0=w;b.Width1=split and w*.06 or w
  end
 end
end
local function spray(part,c,count,speed)
 local e=Instance.new("ParticleEmitter")
 e.Enabled=false;e.Rate=0;e.Texture="rbxasset://textures/particles/sparkles_main.dds"
 e.Color=ColorSequence.new(white,c);e.LightEmission=.93;e.LightInfluence=0
 e.Orientation=Enum.ParticleOrientation.VelocityParallel
 e.Lifetime=NumberRange.new(.29,.69);e.Speed=NumberRange.new(speed*.32,speed)
 e.SpreadAngle=Vector2.new(110,110);e.Drag=3;e.Acceleration=V(0,-14,0)
 e.Size=NumberSequence.new(.41,0);e.Squash=NumberSequence.new(-.75)
 e.Transparency=NumberSequence.new(.09,1);e.Parent=part;e:Emit(count)
end
local function light(p,c,r)
 local l=Instance.new("PointLight",p)
 l.Color=c;l.Brightness=0;l.Range=math.clamp(r,5,17);l.Shadows=false
 return l
end
function R.wave(pos,c,r,life,rare)
 if not allowed(pos) then return end
 local p=anchor(pos,life)
 local wave=circle(p,c);local border=circle(p,white)
 local halo=rare and circle(p,Color3.fromHex("FFD979"))
 local glow=light(p,c,r*2)
 spray(p,c,rare and 26 or 14,r*3)
 animate(p,life,function(u)
  local t=1-(1-u)^3
  local frame=C(0,.06+t*.21,0)*A(math.pi/2,0,t*2)
  wave(frame,r*(.07+.93*t),.36*(1-u)^2,true)
  border(frame,r*(.08+.86*t),.064*(1-u))
  if halo then halo(C(0,r*.67,0)*A(.18,.32,t*1.3),r*(.29+.45*t),.15*(1-u)) end
  glow.Brightness=2.6*(1-u)^3
 end)
end
function R.rise(pos,r,c,rare)
 if not allowed(pos) then return end
 stage(pos,rare and 1 or .62,1.32)
 local p=anchor(pos,1.48)
 local rings={circle(p,c),circle(p,c:Lerp(white,.48))}
 local stream={}
 for i=1,rare and 6 or 3 do
  local a,b=point(p,Vector3.zero),point(p,Vector3.zero)
  local line=arc(p,a,b,i%2==0 and c or c:Lerp(white,.36),.24,.01)
  stream[i]={a,b,line}
 end
 local glow=light(p,c,r*3)
 animate(p,1.48,function(u)
  local lift=math.clamp((u-.12)/.7,0,1)
  local intensity=math.sin(math.pi*u)
  local h=r*(.12+lift*1.48)
  for i,ring in ipairs(rings) do
   ring(C(0,h*(.35*i),0)*A(math.pi/2+.19*math.sin(u*6+i),.16,i*3+u*5),
    r*(.9-.53*lift+.08*i),intensity*(i==1 and .1 or .16),true)
  end
  for i,t in ipairs(stream) do
   local angle=tau*i/#stream+u*4
   t[1].CFrame=A(0,angle,0)*C(r*.88,.08,0)*A(0,math.pi/2,.46)
   t[2].CFrame=A(0,angle+2.4,0)*C(r*(.8-.51*lift),h,0)*A(0,math.pi/2,.83)
   t[3].CurveSize0=r*.84;t[3].CurveSize1=r*.71;t[3].Width0=.24*intensity;t[3].Width1=.012*intensity
  end
  glow.Brightness=2.1*intensity
 end)
 task.delay(1.15,function() R.wave(pos,c,r*1.29,.68,rare) end)
end
function R.gather(r,pos,c,life,kind)
 if not allowed(pos) then return end
 stage(pos,kind=="Breath" and .76 or .39,life+.22)
 local p=anchor(pos,life)
 local l=light(p,c,9)
 local ring=circle(p,c)
 local points={}
 for i=1,4 do
  local a=point(p,Vector3.zero);local b=point(p,Vector3.zero)
  local line=arc(p,a,b,c,.025,.14)
  points[i]={a,b,line}
 end
 animate(p,life,function(u)
  p.Position=r.socket or pos
  local k=1-u
  ring(A(.48,u*2,u*4),.26+1.47*k,.105*math.sin(u*math.pi),true)
  for i,t in ipairs(points) do
   local frame=A(i*.74,i*1.57+u*5,i*.59)
   t[1].CFrame=frame*C(2.45*k,0,0)*A(0,1.6,0)
   t[2].CFrame=frame*A(0,1.45,0)*C(.17,0,0)
   t[3].CurveSize0=k*2;t[3].CurveSize1=k*.7
  end
  l.Brightness=1.35*u*u
 end)
end
function R.breath(r,origin,goal,c,life)
 if not allowed(origin) or (origin-goal).Magnitude<.25 then return end
 local p=anchor(origin,life)
 local a,b=point(p,Vector3.zero),point(p,Vector3.zero)
 local core=arc(p,a,b,white,.37)
 local aura=arc(p,a,b,c,1.38);aura.Transparency=NumberSequence.new(.27,.61)
 local limbs,rings={},{}
 for i=1,3 do
  local l,h=point(p,Vector3.zero),point(p,Vector3.zero)
  limbs[i]={l,h,arc(p,l,h,i==1 and white or c,.16,.025)}
  rings[i]=circle(p,i==1 and white or c)
 end
 local stamp=r.gather
 animate(p,life,function(u)
  local src=r.gather==stamp and r.socket or origin
  if (src-origin).Magnitude>6 then src=origin end
  local dir=goal-src
  if dir.Magnitude<.1 then return end
  p.Position=src
  local cf=CFrame.lookAt(Vector3.zero,dir)
  local len=dir.Magnitude*math.min(1,.62+u*6)
  local k=math.min(1,(1-u)*3.3)*(.91+.09*math.cos(u*41))
  b.Position=cf.LookVector*len
  core.Width0=.49*k;core.Width1=.28*k;aura.Width0=1.3*k;aura.Width1=1.67*k
  for i,t in ipairs(limbs) do
   local frame=cf*A(0,0,u*7+i*tau/3)
   t[1].CFrame=frame*C(.18,0,0)
   t[2].CFrame=frame*C(-.25,0,-len)
   t[3].CurveSize0=2*k;t[3].CurveSize1=2*k;t[3].Width0=.2*k
   local phase=(i/3+u*1.69)%1
   rings[i](frame*C(0,0,-len*phase),(.46+phase*1.27)*k,.146*k*(1-phase),true)
  end
 end)
end
-- Blue fire fans out into the marked area. The jaw can move, the endpoint cannot.
function R.blueFire(r,origin,goal,floor,c)
 if not allowed(origin) or (goal-origin).Magnitude<.1 then return end
 local p=anchor(origin,.85)
 local glow=light(p,c,14)
 local stamp=r.gather
 local jets={}
 for i=0,6 do
  local a,b=point(p,Vector3.zero),point(p,Vector3.zero)
  local beam=arc(p,a,b,c,.15)
  beam.Color=ColorSequence.new(i==0 and white or Color3.fromHex("95FAFF"),i==0 and Color3.fromHex("60E8FF") or Color3.fromHex("143BFF"))
  beam.Transparency=NumberSequence.new(i==0 and .05 or .32,i==0 and .2 or .88)
  jets[i+1]={a,b,beam}
 end
 stage(origin,.7,.55)
 animate(p,.85,function(u)
  local src=r.gather==stamp and r.socket or origin
  if (src-origin).Magnitude>7 then src=origin end
  local delta=goal-src
  if delta.Magnitude<.1 then return end
  p.Position=src
  local look=CFrame.lookAt(Vector3.zero,delta)
  local size=math.min(1,u*13+.18,(1-u)*3.4)
  glow.Brightness=size*2
  for j,t in ipairs(jets) do
   local core=j==1
   local f=look*A(0,0,j*tau/6+u*3)
   local length=delta.Magnitude*math.min(1,.38+u*10)*(core and 1 or .88+.12*math.sin(j*9+u*32))
   local wave=math.sin(35*u+2*j)
   t[1].CFrame=f*C(core and 0 or .19,0,0)*A(0,1.15,0)
   t[2].CFrame=f*C(core and 0 or (1.95+.55*wave)*size,0,-length)*A(0,2,0)
   t[3].CurveSize0=length*.28;t[3].CurveSize1=length*.28
   t[3].Width0=(core and .64 or .42)*size
   t[3].Width1=(core and 1.2 or 1.65+.58*wave)*size
  end
 end)
 R.wave(floor,c,5.8,.69,false)
 local pool=anchor(goal,.91)
 local impact=light(pool,c,13)
 spray(pool,c,20,17)
 animate(pool,.91,function(u) impact.Brightness=3*(1-u)^2 end)
end
function R.fork(pos,c,r)
 if not allowed(pos) then return end
 local p=anchor(pos,.31)
 local previous=point(p,Y*10)
 local lines={}
 for i=1,8 do
  local cur=point(p,i==8 and Y*.09 or V(math.sin(i*7.6)*.69,10-i*1.25,math.sin(i*11)*.65))
  table.insert(lines,arc(p,previous,cur,c,.45))
  table.insert(lines,arc(p,previous,cur,white,.14))
  if i==3 or i==5 then
   local tip=point(p,V(math.sin(i)*r,0,math.cos(i)*r))
   table.insert(lines,arc(p,cur,tip,c,.15,.01))
  end
  previous=cur
 end
 animate(p,.31,function(u)
  local k=(1-u)^2
  for j,b in ipairs(lines) do
   b.Width0=(j%2==0 and .12 or .36)*k;b.Width1=b.Width0*.76
  end
 end)
end
return R
