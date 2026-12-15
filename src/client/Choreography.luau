local curves=require(game.ReplicatedStorage.BeastboundShared.Motion)
local rad=math.rad
return function(r,m,activity,age,wind,action,now,dt)
 local phase=r.phase/(math.pi*2)%1
 local clip
 if age>=0 and age<wind+.38 then
  clip=curves[action] and action or "Bite"
  phase=age<wind and .6*age/math.max(.01,wind) or .6+.4*(age-wind)/.38
 elseif (r.form=="bird" or r.form=="dragon" or r.form=="insect") and activity~="Sleeping" then
  clip="Flight";phase=(now*(r.form=="insect" and 5.8 or r.form=="bird" and 2.55 or 1.12)+r.scale*8/6.283)%1
 elseif r.speed>1 then
  clip=m:GetAttribute("Injured") and "Limp" or r.speed>10 and "Run" or "Walk"
  if r.form=="rabbit" or r.form=="cat" and r.speed>13 then clip="Leap" end
 elseif activity=="Sleeping" or activity=="Drinking" or activity=="Feeding" or activity=="Foraging" then
  clip=activity=="Foraging" and "Feeding" or activity
  phase=now/(activity=="Sleeping" and 4 or 1.2)%1
 elseif m:GetAttribute("Exhausted") or m:GetAttribute("Injured") then
  clip="Pant";phase=now%.8/.8
 elseif (now+r.scale*13)%14<2.2 then
  clip="Grooming";phase=(now+r.scale*13)%14/2.2
 end
 local track=curves[clip]
 local pose=r.pose or {0,0,0,0,0};r.pose=pose
 local u=track and math.clamp(phase,0,.99999)*(#track-1) or 0
 local i=math.floor(u)+1
 local blend=1-math.exp(-dt*(age<wind+.38 and 32 or 16))
 for j=1,5 do
  local value=track and math.lerp(track[i][j],track[i+1][j],u%1) or 0
  pose[j]=math.lerp(pose[j],j==1 and value or rad(value),blend)
 end
 return pose
end
