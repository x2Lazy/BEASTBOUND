-- Pick a destination once per decision. Keep the individual animal's heading,
-- preferred stride and attention span between decisions, including after a chase.
local shared=game.ReplicatedStorage.BeastboundShared
local A=require(shared.Atlas)
local B=require(shared.Bestiary)
local V=Vector3.new
local function flat(v) return V(v.X,0,v.Z) end
local function limit(v,n)
 return v.Magnitude>n and v.Unit*n or v
end
local function init(w)
 local rng=Random.new(w.g.seed)
 local d=B.byName[w.g.species]
 local water=w.role=="Water"
 local air=w.role=="Sky"
 local shy=w.g.temper<2
 local route=A.routes[d.route]
 return {rng=rng,dir=Vector3.zAxis,reach=air and 58 or water and 47 or shy and 22 or 31,
  cruise=(air and 12 or water and (d.form=="serpent" and 5 or 7) or d.speed*.31)*rng:NextNumber(.84,1.24),
  pause=rng:NextNumber(.6,1.7),water=water,air=air,shy=shy,
  center=water and V(route.lakeX,-4,route.z),next=0}
end
local function choose(w,t,now,away)
 local rng=t.rng
 local best,score=nil,-math.huge
 local pos=w.position
 for i=1,6 do
  local a=rng:NextNumber(-math.pi,math.pi)
  local dir=V(math.cos(a),0,math.sin(a))
  local span=t.reach*rng:NextNumber(.38,1.18)
  local p=w.home+limit(flat(pos-w.home)+dir*span,t.reach)
  if t.water then p=t.center+limit(flat(p-t.center),118) end
  local delta=flat(p-pos)
  if delta.Magnitude<5 then continue end
  local h,water=A.sample(p.X,p.Z)
  if not t.water and not t.air and (water<4 or math.abs(h-pos.Y)>5) then continue end
  local value=rng:NextNumber()+delta.Unit:Dot(t.dir)*.55
  if away then value+=delta.Unit:Dot(away)*4 end
  if value>score then score=value;best=p end
 end
 t.goal=best or w.home
 local dir=flat(t.goal-pos)
 if dir.Magnitude>.1 then t.dir=dir.Unit end
 t.speed=t.cruise*rng:NextNumber(.73,1.26)*(away and 1.65 or 1)
 t.next=now+math.min(12,dir.Magnitude/t.speed+2)
 t.state=away and "Startled" or t.air and (rng:NextNumber()<.48 and "Gliding" or "Soaring")
  or t.water and "Swimming" or t.shy and "Exploring" or "Patrolling"
 if t.air then w.altitude=rng:NextNumber(3,12) end
end
return function(ctx,w,now,act)
 local t=w.trail or init(w);w.trail=t
 local away
 if t.shy and now>=(t.alert or 0) and not w.distant then
  for p in pairs(ctx.states) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local d=flat(w.position-root.Position)
    if d.Magnitude>0 and d.Magnitude<9 and root.AssemblyLinearVelocity:Dot(d.Unit)>5 then
     away=d.Unit;t.alert=now+9;break
    end
   end
  end
 end
 if away then choose(w,t,now,away)
 elseif t.goal and (flat(t.goal-w.position).Magnitude<2.4 or now>=t.next) then
  t.goal=nil
  local rest=t.rng:NextNumber(.65,3.4)*t.pause
  t.next=now+(t.air and .05 or rest)
  t.state=t.water and "Drifting" or t.air and "Gliding" or t.rng:NextNumber()<.48 and "Foraging" or "Listening"
 elseif not t.goal and now>=t.next then choose(w,t,now) end
 act(w,t.state,t.goal or w.position,t.goal and t.speed or 0)
end
