-- Strategic decisions run twice per second. Movement still uses the server's
-- normal collision and routing code. Wildlife encounters never award player XP.
local explore=require(script.Parent.TrailSense)
local E={}
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local V=Vector3.new
local function flat(v) return v*V(1,0,1) end
local function dist(a,b) return flat(a-b).Magnitude end
local function point(c,x,z) return V(c.x+x,0,c.z+z) end
local function night()
 local hour=game.Lighting.ClockTime
 return hour>=19 or hour<6
end
local midnight={"Owl","Mothwing","Raven"}
local locations={2,3,7}
function E.spawn(i)
 if i<83 then return end
 if i>=118 then
  local j=i-117
  if not night() or not locations[j] then return end
  local id=locations[j]
  return {zone=id,species=midnight[j],role="Moonlit",pos=point(A.camps[id],-22,21),level=18+j*4}
 end
 local id=math.floor((i-83)/5)+1
 local j=(i-83)%5
 local c=A.camps[id]
 local level=({1,6,12,17,22,32,19})[id]
 return {zone=id,species=j<3 and c.family or c.hunter,role=({"Parent","Herd","Young","Alpha","Pack"})[j+1],
  pos=point(c,({-19,-23,-24,17,21})[j+1],({10,16,8,13,20})[j+1]),level=j==2 and 1 or level}
end
function E.start(ctx)
 local wild=ctx.wild
 local rng=Random.new()
 local api={}
 local nextThink=0
 local rare={}
 local function free(w,now)
  return w and w.hp>0 and wild[w.index]==w and not w.enemy and not w.trainer and not w.boss and not w.bondOwner
   and not w.chasing and not w.reserved and not w.claimed and now>=(w.calmUntil or 0)
 end
 local function act(w,state,goal,pace,face)
  w.activity=state;w.destination=goal;w.cruise=pace;w.watch=face
 end
 local function describe(w,state)
  if w.model:GetAttribute("Activity")==state then return end
  w.model:SetAttribute("Activity",state)
  ctx.refresh(w)
 end
 local function needs(w,now,rain)
  local b=w.bio
  if not b then
   b={food=rng:NextNumber(10,79),water=rng:NextNumber(15,82),last=now}
   w.bio=b
   if w.role=="Alpha" then b.food=83 end
   if w.role=="Herd" then b.water=90 end
  end
  local elapsed=math.min(2,now-b.last);b.last=now
  b.food=math.min(100,b.food+elapsed*.78)
  b.water=math.min(100,b.water+elapsed*(rain and .26 or 1.06))
  w.model:SetAttribute("Hunger",math.floor(b.food/5)*5)
  w.model:SetAttribute("Thirst",math.floor(b.water/5)*5)
  return b
 end
 local function daily(w,now,rain,dark)
  if w.index>=130 then
   local b=needs(w,now,rain)
   if (b.rest or 0)>now then act(w,b.meal,w.position,0);return end
   if w.role=="Shore" and dark and (now+w.index*13)%89<21 then
    act(w,"Sleeping",w.position,0);return
   end
   return explore(ctx,w,now,act)
  end
  local b=needs(w,now,rain)
  local role=w.role
  local camp=A.camps[w.zone]
  local nocturnal=role=="Moonlit" or w.g.species=="Owl" or w.g.species=="Firefly" or w.g.species=="Raven"
  local young=role=="Young"
  local parent=young and wild[w.index-2]
  local near=dist(w.home,point(camp,0,0))<64
  if (b.rest or 0)>now then act(w,b.meal,w.position,0);return end
  if (b.water>76 or b.food>74) and not young then
   local drink=b.water>=b.food
   local goal=point(camp,drink and 14 or -14,-6)
   if not near then
    -- Isolated animals forage near home, using a local dew patch or grass.
    local angle=w.index*2.4
    goal=w.home+V(math.cos(angle)*8,0,math.sin(angle)*8)
   end
   if dist(w.position,goal)<5 then
    b.meal=drink and "Drinking" or "Foraging";b.rest=now+4
    if drink then b.water=0 else b.food=0 end
    act(w,b.meal,w.position,0,goal)
   else act(w,drink and "Seeking water" or "Seeking food",goal,6) end
  elseif dark~=nocturnal and not w.boss and (now+w.index*7)%65<44 then
   act(w,"Sleeping",w.position,0)
  elseif rain and w.g.temper<3 then
   act(w,"Taking cover",near and point(camp,(w.index%5)-2,1) or w.home,8)
  elseif young and parent and not parent.trainer then
   act(w,"Following parent",parent.position+V(-3,0,3),8)
  elseif role=="Herd" or role=="Pack" then
   local lead=wild[w.index-1]
   if lead and not lead.trainer then act(w,role=="Herd" and "Herding" or "Patrolling",lead.position+V(5,0,4),7) end
  elseif not w.boss then
   explore(ctx,w,now,act)
  end
 end
 local function hunt(w,now)
  local b=w.bio
  if not b or b.food<54 or now<(b.retry or 0) or w.g.level<=3 or w.activity=="Sleeping" then return end
  local prey=b.prey
  if not free(prey,now) or prey.threat or dist(prey.position,w.home)>50 then
   prey=nil
   local best=workspace:GetAttribute("Weather")=="Mist" and 18 or 43
   for _,v in pairs(wild) do
    if v.zone==w.zone and (w.index<130 or w.role==v.role) and free(v,now) and (v.role=="Young" or v.g.temper<=1) and v.g.species~=w.g.species
     and not v.threat and dist(v.position,w.home)<46 then
     local gap=dist(w.position,v.position)
     if gap<best and not ctx.blocked(w,flat(v.position-w.position)) then best=gap;prey=v end
    end
   end
   b.prey=prey;b.untilTime=now+7
  end
  if not prey then return end
  local diff=flat(prey.position-w.position)
  local dir=diff.Magnitude>.1 and diff.Unit or V(0,0,1)
  local parent=prey.role=="Young" and wild[prey.index-2]
  prey.threat=w
  act(prey,"Escaping",prey.home+dir*18,13)
  if free(parent,now) and dist(parent.position,prey.position)<23 then
   act(parent,"Protecting young",prey.position-dir*4,15,w.position)
   if dist(parent.position,w.position)<9 then
    ctx.animate(parent,now,.4,"Cast")
    b.prey=nil;b.retry=now+20;b.rest=now+1;b.meal="Retreating"
    act(w,"Retreating",w.home,14);return
   end
  end
  -- Cornered territorial animals turn and contest a hunt. No player loot.
  if diff.Magnitude<6 and prey.g.level>3 and prey.g.temper>0 and (prey.contest or 0)<now then
   prey.contest=now+15
   ctx.animate(prey,now,.42,"Bite")
   act(prey,"Standing ground",prey.position,0,w.position)
   w.model:SetAttribute("HitAt",now+.42)
   if prey.g.level+2>=w.g.level then
    b.prey=nil;b.retry=now+18;b.rest=now+1.5;b.meal="Retreating"
    act(w,"Retreating",w.home,13);return
   end
  end
  if now>b.untilTime or diff.Magnitude<4 then
   if diff.Magnitude<4 then
    ctx.animate(w,now,.32,"Bite")
    b.food=0;b.rest=now+3;b.meal="Feeding"
    prey.model:SetAttribute("HitAt",now)
    act(w,"Feeding",w.position,0)
   end
   b.prey=nil;b.retry=now+25;return
  end
  act(w,"Hunting",prey.position,14)
  local pack=w.role=="Alpha" and wild[w.index+1]
  if free(pack,now) then act(pack,"Flanking",prey.position+dir:Cross(V(0,1,0))*5,13) end
 end
 function api.tick(now)
  if now<nextThink then return end
  nextThink=now+.5
  local rain=workspace:GetAttribute("Weather")=="Rain"
  local dark=night()
  for _,w in pairs(wild) do w.claimed=nil;w.threat=nil;act(w,nil) end
  for _,s in pairs(ctx.states) do if s.target then s.target.claimed=true end end
  for i=118,120 do
   local w=wild[i]
   if dark and not rare[i] then
    rare[i]=true
    if not w and rng:NextNumber()<.38 then ctx.spawnWild(i) end
   elseif not dark then
    rare[i]=nil
    if free(w,now) then w.hp=0;w.model:Destroy();wild[i]=nil end
   end
  end
  for _,w in pairs(wild) do if free(w,now) then daily(w,now,rain,dark) end end
  for _,w in pairs(wild) do
   if free(w,now) and (w.role=="Alpha" or w.g.temper==3 and w.role~="Pack") then hunt(w,now) end
  end
  for _,w in pairs(wild) do
   describe(w,w.bondOwner and "Bonding" or w.enemy and "Fighting" or w.chasing and "Pursuing" or w.activity or "Roaming")
  end
 end
 function api.move(w,dt)
  if not w.destination or w.reserved or w.claimed then return false end
  w.face=w.watch;w.pace=w.cruise
  ctx.move(w,ctx.route(w,w.destination),dt,w.watch~=nil)
  w.pace=nil
  return true
 end
 return api
end
return E
