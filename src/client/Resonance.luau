-- Local timed geometry. Server positions and hit windows own gameplay.
local RS=game.ReplicatedStorage
local R=require(script.Parent.Radiance)
local moves=require(RS.BeastboundShared.Signatures)
local player=game.Players.LocalPlayer
local T=game:GetService("TweenService")
local D=game:GetService("Debris")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Y=Vector3.yAxis
local white=Color3.fromHex("F5FFFF")
local gold=Color3.fromHex("FFCB54")
local dark=Color3.fromHex("211438")
local tau=2*math.pi
local folder=Instance.new("Folder",workspace)
folder.Name="Resonance"
local jobs={}
local Fx={}
local cue=Instance.new("BindableEvent",script)
cue.Name="Accent"
local function low() return player:GetAttribute("ReducedFX") end
local function visible(pos)
 local camera=workspace.CurrentCamera
 return camera and (pos-camera.CFrame.Position).Magnitude<(low() and 70 or 148) and #folder:GetChildren()<(low() and 65 or 245)
end
local function part(cf,size,color,life,shape)
 local v=Instance.new("Part")
 v.Name="Echo";v.Anchored=true;v.CanCollide=false;v.CanTouch=false;v.CanQuery=false;v.CastShadow=false
 v.Material=Enum.Material.Neon;v.Color=color;v.Shape=shape or Enum.PartType.Block
 v.Size=size;v.CFrame=cf;v.Parent=folder;D:AddItem(v,life+.08)
 return v
end
local function tween(p,t,props,delay)
 T:Create(p,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,delay or 0),props):Play()
end
local function strand(a,b,width,color,life,bow)
 local length=(b-a).Magnitude
 if length<.05 then return end
 local p=part(C(a),V(.02,.02,.02),color,life);p.Transparency=1
 local l=Instance.new("Attachment",p);local r=Instance.new("Attachment",p)
 l.CFrame=A(0,0,math.pi/2);r.CFrame=C(b-a)*A(0,0,-math.pi/2)
 local beam=Instance.new("Beam")
 beam.Attachment0=l;beam.Attachment1=r;beam.Width0=width;beam.Width1=width*.62
 beam.Color=ColorSequence.new(white,color);beam.FaceCamera=true
 beam.LightEmission=.95;beam.LightInfluence=0;beam.Segments=12
 beam.CurveSize0=bow or 0;beam.CurveSize1=bow or 0;beam.Parent=p
 tween(beam,life*.68,{Width0=0,Width1=0},life*.32)
end
local function orb(pos,r,c,t)
 local p=part(C(pos),Vector3.one*.1,c,t,Enum.PartType.Ball)
 tween(p,t,{Size=Vector3.one*r,Transparency=1})
end
local function orbit(base,r,c,life,tilt,n,spin,climb)
 local bits={}
 for i=1,n do
  local piece=part(C(base),V(.12,.1,r*tau/n*.8),i%4==0 and white or c,life)
  tween(piece,life*.38,{Transparency=1},life*.62)
  bits[i]=piece
 end
 local now=os.clock()
 local function update(t)
  local u=(t-now)/life
  if u>=1 then return true end
  local center=C(base+Y*climb*u)*A(tilt,0,0)
  local dist=r*(.42+.58*math.min(1,u*4))
  for i,b in bits do
   b.CFrame=center*A(0,i*tau/n+u*spin,0)*C(dist,0,0)
  end
 end
 update(now);table.insert(jobs,update)
end
game:GetService("RunService").Heartbeat:Connect(function()
 local now=os.clock()
 for i=#jobs,1,-1 do if jobs[i](now) then table.remove(jobs,i) end end
end)
local function fracture(pos,r,c,n,life)
 for i=1,n do
  local pivot=C(pos)*A(0,i*tau/n+.15*math.sin(i*7),0)
  for j=1,2 do
   local len=r*(j==1 and .62 or .38)
   local f=pivot*A(0,j==1 and .17 or -.47,0)
   local crack=part(f*C(0,0,-len*.5),V(.11,.04,len),c,life)
   tween(crack,life*.75,{Transparency=1},life*.25)
   pivot=f*C(0,0,-len)
  end
 end
end
local function spires(pos,r,c,count,life,angle)
 for i=1,count do
  local frame=C(pos)*A(0,i*tau/count,0)*C(r,0,0)*A(0,0,angle)
  local h=r*(.68+.13*(i%4))
  local p=part(frame,V(.25,.05,.25),i%3==0 and white or c,life)
  tween(p,life*.27,{Size=V(.24,h,.24),CFrame=frame*C(0,h*.5,0)*A(0,.78,0)})
  tween(p,life*.5,{Size=V(.05,.1,.05),CFrame=frame*C(0,h*1.5,0),Transparency=1},life*.45)
 end
end
function Fx.arrive(pos,sc,c,element,rare)
 if not visible(pos) then return end
 local r=math.clamp(sc*3.25,2.4,7)
 if low() then orb(pos+Y,2,c,.45);return end
 fracture(pos+Y*.08,r*1.32,c,6,1.25)
 R.rise(pos,r,c,rare)
 for i=1,4 do
  local cf=C(pos)*A(0,i*tau/4,0)
  local ribbon=part(cf*C(r*.7,0,0),V(.16,.2,.19),dark,1.08)
  local trail=Instance.new("Trail",ribbon)
  local a=Instance.new("Attachment",ribbon);local b=Instance.new("Attachment",ribbon)
  b.Position=Y*.68;trail.Attachment0=a;trail.Attachment1=b;trail.Lifetime=.4
  trail.Color=ColorSequence.new(c,dark);trail.Transparency=NumberSequence.new(.14,1)
  tween(ribbon,.76,{CFrame=cf*C(-r*.37,r*1.46,r*.64),Transparency=1})
 end
 if rare then
  R.wave(pos,gold,r,1.21,true)
  spires(pos,r,gold,8,1.4,-.32)
 end
 task.delay(.48,function()
  if element=="Ice" then spires(pos,r,c,8,.91,-.42)
  elseif element=="Fire" then spires(pos,r*.75,c,11,.78,.24);orb(pos+Y,r,c,.46)
  elseif element=="Lightning" then
   R.fork(pos,c,r)
  else
   orbit(pos,r*.7,c,.92,.29,10,-4,r*1.38)
   spires(pos,r*.97,c,6,.84,.53)
  end
 end)
end
local Astral=require(script.Parent.Astral)
local styles=require(RS.BeastboundShared.Instinct)
local motifs={"slow","dash","execute","reflect","strike","area","burn","double","bleed","weaken","expose","heal","drain","hybrid","energy"}
local dyes={heal="5CFFBD",shield="66CEFF",reflect="CDA5FF",burn="FF863D",bleed="FA5B92",slow="8DF1FF",energy="FFE784",cleanse="B4FFFF",hybrid="BC80FF"}
function Fx.pattern(kind,from,to,c,tier)
 if not visible(from) then return end
 local color=dyes[kind] and Color3.fromHex(dyes[kind]):Lerp(c,.23) or c
 local r=2.45+math.min(tier or 1,14)*.12
 if low() then orb(to,r,color,.36);return end
 local side=workspace.CurrentCamera.CFrame.RightVector
 local floor=to-Y*1.25
 if kind=="heal" or kind=="cleanse" then
  orbit(floor,r*.65,color,.82,.08,14,6,4)
  if kind=="heal" then
   strand(to-Y,to+Y,.31,color,.6);strand(to-side,to+side,.31,color,.6)
  else R.wave(floor,color,r*1.6,.54,true) end
 elseif kind=="shield" or kind=="reflect" then
  orbit(to,r,color,.86,1.58,18,4,0)
  if kind=="shield" then orb(to,2*r,color,.82)
  else orbit(to,r*.85,white,.51,-.83,14,-5,0) end
 elseif kind=="haste" or kind=="retreat" then
  local axis=workspace.CurrentCamera.CFrame.LookVector*(kind=="haste" and 1 or -1)
  for j=-2,2 do local start=to+side*j*.58;strand(start,start+axis*(6-math.abs(j)),.26,color,.41,j*.42) end
 elseif kind=="energy" then
  for j=1,8 do
   local p=part(C(to+side*math.cos(j*tau/8)*r+Y*math.sin(j*tau/8)*r),Vector3.one*.32,color,.47,Enum.PartType.Ball)
   tween(p,.39,{Position=to,Size=Vector3.one*.05})
  end
  task.delay(.33,function() orb(to,r,color,.3) end)
 elseif kind=="area" then
  fracture(floor,r,color,7,.62);R.wave(floor,color,r*2,.63,true)
 elseif kind=="execute" or kind=="burn" then
  local h=kind=="execute" and 12 or 7
  strand(floor+Y*h,floor,1,color,.44)
  orbit(floor,r*.7,color,.68,.07,17,8,h*.73)
  if kind=="burn" then spires(floor,r*.6,color,6,.6,.36) end
 elseif kind=="double" or kind=="bleed" then
  for j=-1,1 do
   if j==0 and kind=="double" then continue end
   task.delay((j+1)*(kind=="double" and .13 or .145),function()
    local p=to+side*(j*.68)
    local axis=Y+side*(kind=="double" and j or .68)
    strand(p+axis*r,p-axis*r,.47,color,.28,1.45)
    strand(p+axis*r,p-axis*r,.11,white,.18,1.45)
   end)
  end
 elseif kind=="drain" then
  for j=-1,1,2 do strand(to,from,.24,color,.64,j*3) end
  local pulse=part(C(to),Vector3.one*.75,color,.47,Enum.PartType.Ball)
  tween(pulse,.42,{Position=from,Transparency=.6})
 elseif kind=="slow" then spires(floor,r,color,8,.78,.35)
 elseif kind=="weaken" then orbit(to+Y*r,r,color,.7,-.15,16,-7,-r*1.5)
 elseif kind=="expose" then R.fork(floor,color,r);orbit(to,r,white,.51,1.57,10,4,0)
 elseif kind=="dash" then
  for j=-1,1 do strand(from+side*j,to,.39,color,.39,j) end
 elseif kind=="hybrid" then
  for j=-1,1,2 do orbit(to+side*j*r*.67,r*.82,j==1 and color or gold,.72,j*.74,14,j*7,0) end
 else strand(from,to,.54,color,.25);orb(to,r,color,.26) end
end
function Fx.cast(r,m,age,wind,action,color)
 local d=moves[m.Name]
 if not d or action=="Bite" or action=="Cast" or action=="Ultimate" or age<0 or age>=wind+.21 or wind<=0 then return end
 local aim=m:GetAttribute("Aim")
 if not aim or typeof(aim)~="Vector3" then return end
 local stamp=m:GetAttribute("AttackAt")
 local boss=m:GetAttribute("BossName")
 local c=boss=="Azuron" and Color3.fromHex("268AFF") or boss=="Fenroth" and Color3.fromHex("8CE7FF") or color:Lerp(d.tint,.28)
 local f=d.kind
 local dest=aim+Y*1.45
 local sc=r.scale
 local from=r.cf.Position+Y*sc
 if (dest-from).Magnitude>46 or not visible(from) then return end
 local delta=dest-from
 local mouth=r.socket or from+(delta.Magnitude>.1 and delta.Unit or r.cf.LookVector)*math.min(sc*1.45,delta.Magnitude*.4)
 r.socket=mouth
 if r.core and r.core.Parent then r.core.Position=mouth end
 if r.gather~=stamp then
  r.gather=stamp
  local t=math.max(.09,wind-age)
  local core=part(C(mouth),Vector3.one*.1,c,t,Enum.PartType.Ball)
  r.core=core
  R.gather(r,mouth,c,t,f)
  tween(core,t,{Size=Vector3.one*(f=="Breath" and 1.7 or .78),Transparency=.25})
  if not low() then
   if f=="Halo" then orbit(from,sc*2.6,gold,t+.32,1.35,20,2,0) end
   if f=="Vortex" then orbit(aim,3,c,t+.32,.18,16,5,3) end
   for j=1,4+d.id%4 do
    local a=tau*j/(4+d.id%4)
    local p=part(C(mouth+V(math.cos(a)*3,math.sin(a)*3,j%3)),Vector3.one*.32,c,t,Enum.PartType.Ball)
    tween(p,t,{Position=mouth,Size=Vector3.one*.05})
   end
  end
 end
 if age>=wind-.065 and r.release~=stamp then
  r.release=stamp
  cue:Fire(m:GetAttribute("Element"),f,d.id,dest,boss)
  orb(dest,2.8,c,.34)
  if low() then strand(mouth,dest,.28,c,.25);return end
  if boss=="Azuron" then
   R.blueFire(r,mouth,dest,aim,c)
   return
  elseif boss=="Fenroth" then
   R.wave(aim,c,6,.58,false)
   for i=-1,1 do strand(mouth+V(i,.6,0),dest+V(i,-.7,0),.3,c,.32,i*1.4) end
   spires(aim,3,c,7,.64,-.36)
   return
  end
  local style=styles[m.Name]
  if style and #folder:GetChildren()<145 then
   Fx.pattern(motifs[style.gesture],mouth,dest,c,style.trait)
  end
  local n=5+d.id%4
  R.wave(aim,c,d.radius,.54,f=="Halo")
  if m:GetAttribute("Element")=="Lightning" then R.fork(aim,c,d.radius) end
  if f=="Breath" then
   R.breath(r,mouth,dest,c,.65)
  elseif f=="Vortex" then
   orbit(aim,3,c,.65,-.18,16,-5,4.2);spires(aim,3,c,n,.63,-.2)
  elseif f=="Quake" or f=="Halo" then
   fracture(aim+Y*.19,4,c,n,.52);spires(aim,3,f=="Halo" and gold or c,n,.6,-.5)
  elseif f=="Rain" then
   for i=1,n do
    local endPt=aim+V(math.cos(i*2.4),0,math.sin(i*2.4))*2.2
    strand(endPt+V(2,8+i%3,1),endPt,.29,c,.43)
   end
  elseif f=="Orbit" then
   for i=-1,1 do strand(mouth,dest,.32,c,.46,i*2.6) end
  else
   strand(mouth,dest,.42,c,.27,1.3);orbit(dest,2,c,.38,.78,11,4,0)
  end
 end
 return true
end
function Fx.surge(data,rig)
 local src,goal=data.source,data.aim
 local c=data.color
 local caster=rig or {}
 if not low() then R.gather(caster,caster.socket or src.Position,c,.58,"Breath") end
 task.delay(.57,function()
  if not src.Parent or not goal.Parent then return end
  local a,b=caster.socket or src.Position,goal.Position
  if low() then strand(a,b,.24,c,.23);return end
  R.breath(caster,a,b,c,.48)
  for j=1,3 do
   task.delay(.065*j,function()
    if not goal.Parent then return end
    local v=a:Lerp(b,j/3)
    R.fork(v-Y,c,2+j)
    if j==3 then R.wave(b-Y,c,8,.78,true) end
   end)
  end
 end)
end
RS.BeastboundCommand.OnClientEvent:Connect(function(kind,data)
 if kind~="Link" or not visible(data.at) then return end
 local dest=data.at+Y*1.7
 strand(data.a+Y,dest,.58,data.left,.46,2.3)
 strand(data.b+Y,dest,.58,data.right,.46,2.3)
 if not low() then orbit(dest,3,data.left,.51,.64,12,4,0);orbit(dest,3,data.right,.51,-.64,12,-4,0) end
end)
return Fx
