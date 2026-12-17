-- Pair the visible motion with its combat rule. Reused by the lead and companions.
local styles=require(game.ReplicatedStorage.BeastboundShared.Instinct)
local T={}
function T.strike(p,s,r,t,d,assist,hurt,heal,wild,blocked,flat)
 local now=workspace:GetServerTimeNow()
 if t.trainer or t.bondOwner or now<(t.mercy or 0) then return end
 local spec=styles[r.g.species]
 local k,n=spec.gesture,spec.trait
 local fraction=t.hp/t.max
 local rate=assist and .55 or 1
 local function extend(w,key,time) w[key]=math.max(w[key] or 0,now+time*rate) end
 local function restore(f) heal(p,r,math.ceil(f*d)) end
 local function charge(v) s.r.charge=math.min(100,(s.r.charge or 0)+v*rate) end
 local function hit(w,amount) hurt(p,s,w,amount,assist) end
 local function echo(delay,amount)
  task.delay(delay,function()
   if not s.r or r.hp<=0 or s.bond or s.duel or s.target~=t or t.hp<=0 or t.trainer or t.bondOwner or not r.model.Parent or not t.model.Parent then return end
   if assist and not table.find(s.allies,r) or not assist and s.r~=r then return end
   if (r.position-t.position).Magnitude<30 and not blocked(r,flat(t.position-r.position)) then hit(t,amount) end
  end)
 end
 if n==1 then extend(t,"slowUntil",1.7)
 elseif n==2 then extend(t,"weakUntil",1.6)
 elseif n==3 then extend(t,"exposeUntil",1.35)
 elseif n==4 then extend(r,"shieldUntil",1.35)
 elseif n==5 then extend(r,"hasteUntil",2.8)
 elseif n==6 then restore(.15)
 elseif n==7 then charge(6)
 elseif n==8 then r.energy=math.min(100,r.energy+5)
 elseif n==9 then r.weakUntil=0;r.slowUntil=0;r.dotUntil=0
 elseif n==10 then r.nextSkill=math.max(now,(r.nextSkill or now)-.7);r.nextAssist=math.max(now,(r.nextAssist or now)-.7)
 elseif n==11 then if fraction>.7 then d*=1.23 end
 else if fraction<.4 then d*=1.28 end end
 if k==1 then -- interrupt recovery on a hook, without removing an active warning
  t.recover=math.max(t.recover or 0,now+.85*rate)
 elseif k==2 then d*=1+math.min(.22,(r.position-t.position).Magnitude*.018)
 elseif k==3 then d*=1+.28*(1-fraction)
 elseif k==4 then extend(r,"reflectUntil",2.1)
 elseif k==5 then d*=t.intent and 1.32 or 1.04
 elseif k==6 or k==7 or k==14 then
  local nearest,dist=nil,11
  local forward=flat(t.position-r.position)
  for _,w in wild do
   if w==t or w.hp<=0 or w.trainer or w.bondOwner then continue end
   local delta=w.position-(k==6 and r.position or t.position)
   if delta.Magnitude>dist or blocked(r,flat(w.position-r.position)) then continue end
   if k==6 and delta.Magnitude<8 then hit(w,d*.44)
   elseif k==7 then nearest=w;dist=delta.Magnitude
   elseif k==14 and forward:Dot(flat(w.position-r.position))>0 and delta.Magnitude<6 then hit(w,d*.52) end
  end
  if nearest then hit(nearest,d*.6) end
 elseif k==8 then echo(.26,d*.44);d*=.62
 elseif k==9 then echo(.14,d*.35);echo(.31,d*.35);d*=.4
 elseif k==10 then d*=((t.weakUntil or 0)>now or (t.slowUntil or 0)>now) and 1.3 or 1.06
 elseif k==11 then t.nextSkill=math.max(now,t.nextSkill or now)+.85*rate
 elseif k==12 then restore(.29)
 elseif k==13 then extend(t,"slowUntil",2.7);extend(r,"hasteUntil",1.5)
 elseif k==15 then charge(fraction<.5 and 12 or 5) end
 hit(t,d)
end
function T.wild(w,e,damage,now)
 local spec=styles[w.g.species]
 local n,k=spec.trait,spec.gesture
 if n==1 or k==13 then e.slowUntil=now+1.4
 elseif n==2 or k==11 then e.energy=math.max(0,e.energy-9)
 elseif n==5 or k==2 then w.recover=now+.68
 elseif n==9 then w.slowUntil=0;w.weakUntil=0
 elseif n==10 then w.nextSkill=math.max(now,(w.nextSkill or now)-.6)
 else damage*=1.06 end
 return damage*(1.17+.07*(k%5))
end
return T
