local motion=require(script.Parent.WildMotion)
local styles=require(game.ReplicatedStorage.BeastboundShared.Instinct)
-- Time in seconds relative to server contact. Pose columns are lift, pitch,
-- advance, bank, neck, jaw, wing sweep and front-leg tuck.
local Moves=require(game.ReplicatedStorage.BeastboundShared.Signatures)
local A,C=CFrame.Angles,CFrame.new
local pi=math.pi
local function smooth(x) x=math.clamp(x,0,1);return x*x*(3-2*x) end
local function pulse(x,a,b,c,d)
 return smooth((x-a)/(b-a))*(1-smooth((x-c)/(d-c)))
end
-- Windup fractions, then real-time follow-through measured from release.
local profiles={
 Breath={.47,.79,.37,.30, .31,.25,-.23,.04,.44,.76,.77,.14},
 Dive={.31,.62,.05,.31, -.36,-.18,.98,.42,.26,.55,.36,.72},
 Vortex={.43,.72,.24,.39, .68,.20,.38,.31,.31,.43,.34,.08},
 Rain={.35,.64,.25,.32, .70,.28,.18,.23,.24,.40,.91,.45},
 Halo={.45,.76,.11,.33, .63,.28,.46,.04,.37,.44,.17,.83},
 Quake={.54,.76,.09,.38, .49,.29,.54,.06,.16,.51,.23,.94},
 Orbit={.31,.61,.16,.30, .23,.19,.32,.51,.34,.32,.42,.48},
 Bite={.27,.48,.04,.24, -.15,-.11,.54,.16,.27,.62,.07,.16},
 Cast={.42,.70,.12,.29, .14,.13,.23,.13,.20,.26,.18,.17},
 Ultimate={.51,.78,.25,.44, .48,.22,.13,.16,.35,.70,.80,.49}
}
local function sample(r,m,age,wind,action,elapsed,reaction,arrival,aim)
 local d=Moves[m.Name]
 if not d or m:GetAttribute("Ranger") then return end
 local kind=profiles[action] and action or d.kind
 local p=profiles[kind]
 local dodge=reaction=="Dodge" and elapsed>=0 and elapsed<.64
 local casting=wind>0 and age>=0 and age<wind+p[3]+p[4]
 if not casting and not dodge and arrival>1.76 then return end
 local sc=r.scale
 local pose=r.actionPose or {};r.actionPose=pose
 local side=d.id%2==0 and 1 or -1
 local h,tilt,slide,bank,yaw=0,0,0,0,0
 local neck,jaw,wing,tuck,sway,lean=0,0,0,0,0,0
 local step=Vector3.zero
 if casting and not dodge then
  local u=age/wind
  local dt=age-wind
  local load=pulse(u,0,p[1],p[2],1)
  local hit=pulse(dt,-math.min(.16,wind*.32),0,p[3],p[3]+p[4])
  local ease=pulse(dt,p[3],p[3]+p[4]*.47,p[3]+p[4]*.5,p[3]+p[4])
  local follow=pulse(dt,-.06,.06,p[3]+.04,p[3]+p[4])
  local sweep=math.sin(pi*math.clamp((u-.58)/.42,0,1))
  local heavy=kind=="Halo" or kind=="Quake"
  local gather=pulse(u,.01,.19,.20,.48)
  h=p[5]*load-.14*gather-(heavy and .29 or .08)*hit+.11*ease
  tilt=p[6]*load-(heavy and .29 or .12)*hit+.075*ease
  slide=p[7]*hit-.22*load-.12*ease
  bank=side*p[8]*(load-.67*hit)
  yaw=side*(p[8]*.85)*(load-hit)
  neck=p[9]*load-.18*follow
  jaw=p[10]*pulse(dt,-math.min(.25,wind*.5),-.02,p[3],p[3]+p[4]*.74)
  wing=p[11]*(load-.82*follow)
  tuck=p[12]*(load+.3*sweep)-.16*hit
  sway=side*(.38*load-.64*follow+.22*ease)
  if kind=="Dive" and aim then
   local delta=(aim-r.cf.Position)*Vector3.new(1,0,1)
   local travel=pulse(dt,-.31,0,.055,.35)
   if delta.Magnitude>1 then step=delta.Unit*math.clamp(delta.Magnitude-3*sc,0,7)*travel end
   h+=.84*sweep;tilt+=.18*sweep
  elseif kind=="Vortex" then
   yaw+=side*(.78*load-.29*hit)
   lean=.42*load
  elseif kind=="Breath" or kind=="Rain" then
   neck+=.17*hit
   h+=.09*math.sin(24*dt)*hit
  end
 end
 if dodge then
  local t=elapsed
  local sign=m:GetAttribute("DodgeSide") or 1
  local push=pulse(t,0,.065,.07,.15)
  local air=math.clamp((t-.058)/.38,0,1)
  local leap=4*air*(1-air)
  local land=pulse(t,.37,.45,.47,.64)
  h=1.03*leap-.24*push-.28*land
  tilt=.14*math.sin(air*pi*2)-.1*land
  bank=sign*(.2*push-.71*leap+.18*land)
  yaw=sign*.29*leap;lean=-sign*.16*push
  tuck=leap*.74-.14*land;sway=sign*pulse(t,.05,.23,.34,.59)*.72
  wing=-leap*.42+.29*land;neck=-.12*leap+.11*land
 end
 if arrival<1.76 then
  local climb=pulse(arrival,.29,.81,.93,1.28)
  local stand=pulse(arrival,1.14,1.30,1.39,1.76)
  neck+=.23*climb-.17*stand;wing+=.79*climb-.33*stand
  jaw+=.48*pulse(arrival,.76,1.04,1.13,1.43)
  tuck+=.58*climb-.14*stand;sway+=.4*climb
 end
 pose.root=C(lean*sc,h*sc,-slide*sc)*A(tilt,yaw,bank)+r.cf:VectorToObjectSpace(step)
 pose.neck=neck;pose.jaw=jaw;pose.wing=wing;pose.tuck=tuck;pose.sway=sway
 pose.slide=slide;pose.bank=bank;pose.air=dodge or kind=="Dive" or kind=="Rain"
 if casting and not dodge then
  motion.attack(styles[m.Name],age,wind,p[3]+p[4],action,pose,sc)
  if action=="Cast" then motion.cast(m:GetAttribute("CastKind"),pose,age,wind,sc) end
 end
 return pose
end
return sample
