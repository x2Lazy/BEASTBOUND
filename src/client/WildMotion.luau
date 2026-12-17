local styles=require(game.ReplicatedStorage.BeastboundShared.Instinct)
local sin,cos,pi=math.sin,math.cos,math.pi
local C,A=CFrame.new,CFrame.Angles
local M={}
local function smooth(t) t=math.clamp(t,0,1);return t*t*(3-2*t) end
local function bell(t) return sin(math.clamp(t,0,1)*pi)^2 end
function M.attack(style,age,wind,life,action,pose,scale)
 local b=style.rhythm
 local u=age/wind
 local tail=(age-wind)/life
 local coil=bell(u/(b[2]+.14))
 local accent=bell((u-b[1])/(1-b[1]))
 local release=smooth((u-b[2])/(1-b[2]))*(1-smooth(tail))
 local echo=bell((age-wind)/math.min(b[3]+.1,life))
 local side=style.side
 local k=style.gesture
 local power=action=="Bite" and .52 or action=="Cast" and .69 or 1
 local x,y,pitch,yaw,roll,reach=0,0,0,0,0,0
 if k==1 then yaw=.85*coil-.54*release;x=.46*accent;roll=-.3*release
 elseif k==2 then y=1.05*accent;pitch=.48*coil-.36*release;reach=.42*release
 elseif k==3 then y=-.24*coil+.38*release;pitch=-.48*coil+.39*release
 elseif k==4 then x=-.67*coil;roll=.6*coil-.39*release;y=.31*echo
 elseif k==5 then y=.72*coil;pitch=.26*accent-.32*release;reach=.78*release
 elseif k==6 then yaw=1.3*accent-.63*release;roll=.35*accent;x=.6*coil
 elseif k==7 then pitch=.54*coil-.29*release;y=.91*accent-.16*echo
 elseif k==8 then roll=sin(u*pi*2)*accent*.85;y=.73*accent;yaw=-.62*release
 elseif k==9 then x=.63*coil-.58*release;yaw=-.5*accent;pitch=.22*echo
 elseif k==10 then x=.64*coil-.38*accent;reach=-.6*coil+.75*release
 elseif k==11 then y=.49*coil+.34*echo;pitch=.46*accent-.21*echo
 elseif k==12 then reach=-.51*coil+.9*release;roll=.31*release
 elseif k==13 then pitch=-.36*accent+.28*echo;yaw=.72*release;x=-.44*echo
 elseif k==14 then yaw=-.89*coil+.73*release;roll=.35*release;reach=.29*accent
 else pitch=.31*accent-.22*release+.26*echo;reach=.41*release-.29*echo end
 local force=power/math.sqrt(style.weight)
 local contact=smooth(math.abs(age-wind)/.13)
 x*=contact;reach*=contact
 pose.root*=C(x*side*force*scale,y*force*scale,-reach*force*scale)*A(pitch*force,yaw*side*power,roll*side*power)
 pose.neck+=power*(.26*accent-.22*echo-pitch*.38)
 pose.sway+=side*power*(.55*coil-.36*echo)
 pose.wing+=power*(.41*accent-.28*echo)
 pose.tuck+=power*(.31*accent+.24*y)
 pose.jaw+=.18*release
end
function M.enter(style,age,sc)
 local t=(age-.65)/(style.duration-.65)
 if t<=0 or t>=1 then return C() end
 local u=smooth(t)
 local arc=sin(pi*u)
 local side=style.side
 local a=u*2*pi
 local distance=math.min(4,2.7*sc)
 if style.medium=="Sky" then
  return C(side*sin(a)*distance,arc*(2.5+sc),distance*(cos(a)-1))*A(.23*sin(a),-side*a,-side*.72*arc)
 elseif style.medium=="Water" then
  return C(side*sin(a)*distance,arc*(1.4+1.18*sin(a)),distance*(cos(a)-1)*.68)*A(.53*sin(a),-side*a,side*.38*sin(2*a))
 end
 return C(0,bell(t)*.36*sc,-.46*arc)*A(-.2*sin(a),side*arc*.31,0)
end
function M.life(r,activity,now,dt,idle)
 local s=r.style
 local t=now*s.pace+s.id*1.79
 local sleep=activity=="Sleeping"
 local forage=activity=="Foraging" or activity=="Feeding" or activity=="Drinking"
 local stalk=activity=="Hunting" or activity=="Flanking"
 local yaw,pitch,bank,lift=0,0,0,0
 if sleep then
  yaw=.47*s.side;pitch=-.14+.055*sin(t*1.6);bank=s.side*.17;lift=-.15+.042*cos(t*1.6)
 elseif forage then
  pitch=-.14+.15*cos(t*5);yaw=.19*sin(t*2);lift=-.1
 elseif stalk then
  pitch=-.18;lift=-.18;bank=.09*sin(t*3)
 elseif activity=="Escaping" or activity=="Retreating" then
  yaw=.35*sin(t*4);bank=.14*cos(t*5)
 elseif activity=="Protecting young" then yaw=.36*sin(t*3);pitch=.19
 elseif idle then
  local a=bell((t%9)/2.3)
  local k=s.id%6
  if k==0 then yaw=.33*a;pitch=.17*a
  elseif k==1 then pitch=-.19*a;bank=.17*a
  elseif k==2 then pitch=.25*a;lift=.19*a
  elseif k==3 then bank=.19*a*sin(t*6)
  elseif k==4 then yaw=.34*a*sin(t*2)
  else lift=-.22*a;pitch=.18*a end
 end
 local cf=C(0,lift*r.scale,0)*A(pitch,yaw,bank)
 r.life=(r.life or C()):Lerp(cf,1-math.exp(-dt*6))
 return r.life
end
-- Cast channels: gather height, peak lift, forward step, chest pitch, yaw,
-- bank, neck, wing spread and rear-leg push. Time is measured from contact.
local casts={
 shield={-.29,.09,-.24,.21,0,0,-.34,.77,.08},
 heal={-.14,.39,-.08,.26,.13,0,.32,.56,.2},
 cleanse={-.16,.5,.02,.14,.65,.21,.1,1,.36},
 energy={-.28,.23,0,-.09,0,-.15,.46,.89,.29},
 haste={-.21,.22,.56,-.21,.1,.19,.14,-.47,.51},
 reflect={-.34,.17,.28,.01,-.53,-.28,.25,.6,.02},
 retreat={-.12,.41,-.94,.27,.32,-.22,-.33,.27,.58},
 area={.44,-.27,.12,-.39,.18,0,-.38,-.55,.08},
 execute={.26,-.21,.88,-.34,.25,.12,-.24,-.21,.6},
 double={.03,.16,.39,-.12,.8,.33,.15,-.08,.27},
 drain={-.08,.09,-.42,.26,-.3,-.17,.35,.14,.28},
 slow={-.19,.08,.26,-.14,.06,-.14,-.15,.31,.16},
 weaken={-.18,.34,.17,.31,.31,.02,.31,.64,.02},
 expose={.04,.16,.27,.19,-.42,.36,-.31,-.26,.15},
 burn={-.22,.12,.11,.16,.07,.07,.21,.66,.04},
 bleed={-.27,-.08,.64,-.18,-.68,.33,-.07,-.26,.32},
 dash={-.31,.26,1.05,-.21,.05,-.18,.06,-.72,.78},
 hybrid={-.26,.54,.18,.14,.73,-.54,.38,1,.52},
 strike={-.14,.03,.51,-.13,.19,.14,.12,-.19,.11},
}
function M.cast(kind,pose,age,wind,scale)
 local p=casts[kind]
 if not p then return end
 local t=age-wind
 local load=bell(age/wind)
 local hit=smooth((t+.11)/.11)*(1-smooth(t/.41))
 local turn=kind=="double" and hit*cos(t*23) or hit-.55*load
 pose.root*=C(0,(load*p[1]+hit*p[2])*scale,-p[3]*scale*hit)*A(p[4]*turn,p[5]*turn,p[6]*turn)
 pose.neck+=p[7]*hit;pose.sway-=p[5]*turn
 pose.wing+=p[8]*hit;pose.tuck+=p[9]*hit
end
return M
