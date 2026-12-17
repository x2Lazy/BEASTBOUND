-- The server owns each ranger and transfers the individual animal between
-- the public wild index and a single trainer. No replacement pets are spawned.
local Rangers={}
local names={"Mira","Rowan","Kit","Sage","Lio","Bryn","Nia","Sol","Ash","Vale","Ivy","Orin","Pax","Tess","Fin"}
local colors={"37B69D","CE663F","A080CE","629F49","49A6D9","7082DE","E4B451","8DC156","D44D65","EA8546","93C96D","7E93CF","CC9090","F9BF53","67D8C5"}
local Atlas=require(game.ReplicatedStorage.BeastboundShared.Atlas)
for _,name in {"Uma","Jory","Esme","Teo","Pia","Rin","Dara","Niko","Faye","Sora","Eli","Zia","Oren","Skye","Bea","Kai","Yara","Ren","Hugo","Mei","Arlo","Nyx","Wren","Luna"} do
 table.insert(names,name)
 table.insert(colors,colors[1+(#names*7)%15])
end
local hints={
 "Listen for three calls. Echo them in order with 1, 2 and 3.",
 "Try B near a level 1–3 beast with your partner dismissed.",
 "The gold marks in your field guide show which species you own.",
 "A wary beast needs space. Walk slowly and watch its ears.",
 "If a guardian charges, back away from its territory.",
 "Keep your partner close. Hunters can spot us from 23 studs.",
 "Follow the sound of water to find the river crossings.",
 "Open your map and visit the waystones to travel between regions.",
 "A weakened beast is easier to reach. Get it below 30% health.",
 "In a duel, Guard counters Strike. Watch what your rival prepares.",
}
local function rootOf(p)
 return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
local function flat(v) return v*Vector3.new(1,0,1) end
local function actor(ctx,id,pos)
 local m=Instance.new("Model")
 m.Name=names[id];m:SetAttribute("Ranger",id);m:SetAttribute("CreatureRig",true)
 local tint=Color3.fromHex(colors[id])
 local skin=Color3.fromHex(({"CE865C","936048","F0BE8D","AC7045"})[1+id%4])
 local dark=Color3.fromHex("243041")
 local leather=Color3.fromHex("684331")
 local parts={}
 local function add(name,x,y,z,w,h,l,c,group)
  local p=Instance.new("Part")
  p.Name=name;p.Size=Vector3.new(w,h,l);p.Color=c;p.Material=Enum.Material.SmoothPlastic
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  local cf=CFrame.new(x,y,z)
  p:SetAttribute("Rest",cf);p:SetAttribute("Group",group or "body")
  p.Parent=m;table.insert(parts,{p=p,cf=cf})
  return p
 end
 local root=add("Root",0,0,0,1,1,1,dark)
 root.Transparency=1;root:SetAttribute("Rest",nil);table.remove(parts);m.PrimaryPart=root
 add("Coat",0,2.72,0,1.78,1.8,.95,tint)
 add("Belt",0,2.2,0,1.86,.25,1,leather)
 add("Clasp",0,2.2,-.54,.36,.29,.09,Color3.fromHex("F6CB75"))
 add("Pack",0,2.97,.68,1.54,1.55,.68,leather)
 add("Bedroll",0,3.77,.69,1.88,.43,.59,dark)
 add("Scarf",0,3.58,0,1.86,.34,1.14,dark)
 add("Face",0,4.31,0,1.36,1.27,1.19,skin,"head")
 add("Hair",0,4.91,.11,1.55,.59,1.39,leather,"head")
 add("Hat",0,5.21,0,1.68,.48,1.53,tint,"head")
 add("Brim",0,5,0,id%2==0 and 2.64 or 1.86,.17,2,dark,"head")
 for _,a in ipairs({-1,1}) do
  add("Eye",a*.31,4.35,-.61,.12,.2,.06,dark,"head")
  add("Strap",a*.61,2.94,-.5,.17,1.18,.09,leather)
  add("Sleeve",a*1.21,3,0,.6,1.22,.78,tint,"arm"..a)
  add("Hand",a*1.21,2.14,0,.56,.62,.64,skin,"arm"..a)
  add("Trouser",a*.46,1.23,0,.76,1.32,.78,dark,a..":1")
  add("Boot",a*.46,.37,-.09,.8,.73,1,leather,a..":1")
 end
 local gui=Instance.new("BillboardGui",root)
 gui.Size=UDim2.fromOffset(238,49);gui.StudsOffsetWorldSpace=Vector3.yAxis*5;gui.MaxDistance=52
 local l=Instance.new("TextLabel",gui)
 l.Size=UDim2.fromScale(1,1);l.TextColor3=Color3.new(1,1,1);l.BackgroundColor3=dark
 l.BackgroundTransparency=.16;l.TextSize=13;l.Font=Enum.Font.GothamBold;l.TextWrapped=true
 Instance.new("UICorner",l)
 require(game.ReplicatedStorage.BeastboundShared.Filigree).plate(l,Color3.fromHex("F4CD86"))
 local prompt=Instance.new("ProximityPrompt",root)
 prompt.ActionText="Talk";prompt.ObjectText=m.Name;prompt.KeyboardKeyCode=Enum.KeyCode.Q
 prompt.MaxActivationDistance=11;prompt.RequiresLineOfSight=false
 local n={id=id,model=m,parts=parts,root=root,scale=1,g={species="Wolf"},home=pos,
  label=l,prompt=prompt,pace=6,seek=0,settle=0,chat=0,greets={},mood="Exploring"}
 m.Parent=ctx.world
 ctx.rig.pose(n,pos,0,false,false,0)
 return n
end
local function say(n,words,now)
 n.words=words;n.untilTime=now+3.4
end
local function available(ctx,w,now)
 if not w or w.role or w.threat or ctx.wild[w.index]~=w or w.boss or w.enemy or w.bondOwner or w.chasing or w.hp<w.max
  or (w.calmUntil or 0)>now or w.g.temper>1 then return false end
 for _,s in pairs(ctx.states) do if s.target==w then return false end end
 return true
end
function Rangers.start(ctx)
 local api,people={},{}
 local rng=Random.new()
 local guild
 local function walk(r,goal,dt,speed,face)
  r.pace=speed;r.face=face
  ctx.move(r,ctx.route(r,goal),dt,face~=nil)
 end
 local function drop(n,now)
  local w=n.pet
  if not w then return end
  w.model:SetAttribute("Training",nil)
  n.pet=n.reserve;n.reserve=nil;n.freeAt=now+55;n.seek=now+17;n.target=nil;n.goal=nil
  w.trainer=nil;w.pace=nil;w.home=w.position;w.wanderGoal=nil;w.pause=now+2
  w.model:SetAttribute("Trainer",nil);w.model:SetAttribute("WildIndex",w.index)
  w.model:SetAttribute("Activity","Roaming");w.root.WildHealth.Enabled=true;ctx.refresh(w);ctx.wild[w.index]=w
  say(n,"Off you go, "..w.g.species.."!",now)
  ctx.fx(w.position+Vector3.yAxis,ctx.config.Colors[w.g.element],2)
 end
 local function adopt(n,w,now)
  if not available(ctx,w,now) then return end
  ctx.wild[w.index]=nil;w.trainer=n;w.reserved=nil;w.activity=nil
  w.model:SetAttribute("Activity","Traveling");w.model:SetAttribute("Training",n.training)
  if n.pet then n.reserve=n.pet end
  n.pet=w;n.seek=now+24;n.target=nil;n.goal=nil
  w.model:SetAttribute("WildIndex",nil);w.model:SetAttribute("Trainer",n.model.Name)
  w.root.WildHealth.Enabled=false
  n.freeAt=now+rng:NextInteger(64,108)
  say(n,"We did it! Come on, "..w.g.species..".",now)
  ctx.fx(w.position+Vector3.yAxis,ctx.config.Colors[w.g.element],3)
 end
 local function talk(n,p,words,action)
  guild.dialog(n,p,words,action)
 end
 local function show(d,words)
  ctx.remote:FireClient(d.p,"Practice",{id=d.n.id,name=d.n.model.Name,pet=d.n.pet.g.species,
   mine=d.s.r.g.species,hp=d.hp,rival=d.rival,text=words,round=d.round,move=d.move})
 end
 function api.finish(d,words)
  d.n.duel=nil;d.s.duel=nil;d.n.prompt.Enabled=true
  d.n.chat=0;d.n.freeAt=math.max(d.n.freeAt,workspace:GetServerTimeNow()+12)
  say(d.n,words,workspace:GetServerTimeNow())
  if d.p.Parent then ctx.remote:FireClient(d.p,"PracticeEnd",words) end
 end
 local moves={"Strike","Guard","Feint"}
 local counter={Strike="Guard",Guard="Feint",Feint="Strike"}
 local function round(d,action,now)
  if action=="Leave" then api.finish(d,"See you on the trail!") return end
  if not counter[action] or now<d.next then return end
  local a,b=d.s.r,d.n.pet
  local win=action==counter[d.move]
  local draw=action==d.move
  local function damage(r) return 20+math.min(12,math.floor(ctx.config.Species[r.g.species].damage*.5+r.g.level*.12)) end
  d.hp=math.max(0,d.hp-(draw and 8 or win and 0 or damage(b)+math.floor(d.n.training/3)))
  d.rival=math.max(0,d.rival-(draw and 8 or win and damage(a) or 0))
  ctx.animate(a,now,.3,action=="Guard" and "Cast" or "Bite")
  ctx.animate(b,now,.3,d.move=="Guard" and "Cast" or "Bite")
  if not win then a.model:SetAttribute("HitAt",now+.3) end
  if win or draw then b.model:SetAttribute("HitAt",now+.3) end
  local result=draw and "Clash! Both lose 8." or win and action.." beats "..d.move.."!" or d.move.." beats "..action.."."
  if d.hp<=0 or d.rival<=0 then
   guild.record(d)
   if d.hp>0 and d.rival==0 then ctx.award(d.p,d.s,"Ranger",d.n.pet.g.species) end
   api.finish(d,d.hp==d.rival and "A draw! Good match." or d.hp>0 and "You won! Well played." or "I won this time. Rematch?")
   return
  end
  d.move=moves[rng:NextInteger(1,3)];d.round+=1;d.next=now+.8;d.timeout=now+35
  show(d,result)
 end
 function api.command(p,s,root,arg,now)
  if type(arg)~="table" or type(arg.action)~="string" or type(arg.id)~="number" then return end
  local n=people[arg.id]
  if not n then return end
  if s.duel then
   if s.duel.n==n and arg.round==s.duel.round then round(s.duel,arg.action,now) end
   return
  end
  if n.duel or (root.Position-n.position).Magnitude>14 or (n.panic or 0)>now then
   ctx.remote:FireClient(p,"PracticeEnd","Catch up with "..n.model.Name.." when it's safe.") return
  end
  if n.practice then
   local match=n.practice;match.a.practice=nil;match.b.practice=nil
  end
  n.chat=now+20;n.visitor=p
  if arg.action=="Leave" then n.chat=0;return end
  if arg.action=="Quest" then talk(n,p,"","Quest");return end
  if arg.action=="Release" and n.pet then
   drop(n,now);talk(n,p,"Time to let that one roam. Maybe you two will bond.") return
  end
  if arg.action=="Duel" and n.pet then
   local r=s.r
   if not r or r.hp<=0 or s.target or now<(r.combatUntil or 0) or now<(r.busyUntil or 0)
    or (r.position-n.position).Magnitude>21 or (n.pet.position-n.position).Magnitude>15 then
    talk(n,p,"Summon with T and bring your partner close once combat ends.") return
   end
   for _,w in pairs(ctx.wild) do if w.enemy and w.enemy.owner==p then talk(n,p,"Lose that wild beast first!") return end end
   local d={n=n,s=s,p=p,hp=100,rival=100,move=moves[rng:NextInteger(1,3)],round=1,next=now,timeout=now+35}
   n.duel=d;s.duel=d;n.prompt.Enabled=false
   show(d,"Practice only. No injuries or lost energy.") return
  end
  talk(n,p,arg.action=="Hint" and hints[(n.id-1)%#hints+1] or n.pet and "Want to spar with my "..n.pet.g.species.."? Just a friendly match." or
   n.target and "Quiet now. I'm trying to earn this "..n.target.g.species.."'s trust." or "I'm scouting for a new partner. Need a field tip?",arg.action)
 end
 for i=1,#names do
  local route=i>15 and 8+math.floor((i-16)/2)
  local lake=route and Atlas.routes[route]
  local pos=lake and Vector3.new(lake.x+math.sign(lake.x)*12,0,lake.z+(i%2==0 and -13 or 13)) or ctx.ground(ctx.wild[68+i].home+Vector3.new(-4,0,1))

  local n=actor(ctx,i,pos)
  n.lake=lake;n.routeId=route
  people[i]=n
  n.prompt.Triggered:Connect(function(p)
   local s,root=ctx.states[p],rootOf(p)
   local now=workspace:GetServerTimeNow()
   if not s or not s.ready or not root or s.bond or s.duel or now-(s.talkAt or 0)<.4 then return end
   s.talkAt=now;api.command(p,s,root,{id=i,action="Talk"},now)
  end)
 end
 guild=require(script.Parent.Guild).start(ctx,people,say,walk)
 api.status=guild.status
 local function alarm(n,w,now)
  if n.duel then return end
  if now>(n.panic or 0) then
   say(n,({"Run! ","Watch out! ","Behind us! "})[rng:NextInteger(1,3)]..w.g.species.."!",now)
   for _,friend in ipairs(people) do
    if friend~=n and not friend.duel and (friend.position-n.position).Magnitude<23 then
     say(friend,"This way! Hurry!",now);friend.panic=now+3;friend.danger=w
    end
   end
  end
  n.panic=now+2.3;n.danger=w;n.chat=0;n.target=nil;n.trust=nil;n.goal=nil
 end
 function api.react(w,dt,now)
  if now<(w.calmUntil or 0) or w.activity=="Sleeping" or w.activity=="Hunting" or w.activity=="Flanking" then
   w.chasing=nil;w.model:SetAttribute("Pursuit",nil);return false
  end
  local radius=ctx.config.Bestiary.radius(w.g)
  if w.chasing then
   local n=w.chasing
   if n.duel or now>w.giveUp or (n.position-w.home).Magnitude>38 then
    w.chasing=nil;w.calmUntil=now+9;w.wanderGoal=w.home;w.wanderUntil=now+8;w.pause=0
    w.model:SetAttribute("Pursuit",nil)
    return false
   end
   alarm(n,w,now)
   if (n.position-w.position).Magnitude<4 and now>(w.snap or 0) then
    w.snap=now+1.5;ctx.animate(w,now,.38,"Bite");w.giveUp=math.min(w.giveUp,now+.6)
   end
   ctx.move(w,ctx.route(w,n.position),dt,false)
   return true
  end
  if now>=(w.look or 0) then
   w.look=now+.45
   if radius>0 then
    for _,n in ipairs(people) do
     local delta=n.position-w.position
     if not n.duel and delta.Magnitude<radius and (n.position-w.home).Magnitude<33 and not ctx.blocked(w,flat(delta)) then
      w.chasing=n;w.giveUp=now+5;w.model:SetAttribute("Pursuit",n.model.Name);alarm(n,w,now);return true
     end
    end
   elseif w.g.temper==1 then
    for p,s in pairs(ctx.states) do
     local root=rootOf(p)
     if root and not s.bond then
      local away=flat(w.position-root.Position)
      if away.Magnitude<7 and away.Magnitude>.1 then
       w.wanderGoal=w.home+away.Unit*13;w.wanderUntil=now+4;w.pause=0;w.hasteUntil=now+1.2
      end
     end
    end
   end
  end
  return false
 end
 local function think(n,dt,now)
  if n.duel then
   local d=n.duel
   local root=rootOf(d.p)
   if not root or not d.s.r or now>d.timeout or (root.Position-n.position).Magnitude>24 then api.finish(d,"Practice ended.") return end
   n.mood="Sparring"
   local a,b=d.s.r,n.pet
   local dir=flat(root.Position-n.position)
   dir=dir.Magnitude>.1 and dir.Unit or Vector3.xAxis
   local center=n.position+dir*4+dir:Cross(Vector3.yAxis)*3
   walk(a,center+dir*2.3,dt,13,b.position);a.pace=nil
   walk(b,center-dir*2.3,dt,13,a.position)
   walk(n,n.position,dt,6,center);return
  end
  if now<(n.panic or 0) then
   n.mood="Fleeing"
   local away=flat(n.position-n.danger.position)
   if away.Magnitude<.1 then away=Vector3.zAxis end
   local dir=away.Unit
   for _,angle in ipairs({0,.85,-.85,1.65,-1.65}) do
    local v=CFrame.Angles(0,angle,0):VectorToWorldSpace(dir)*9
    if not ctx.blocked(n,v) then dir=v.Unit;break end
   end
   walk(n,n.position+dir*11,dt,19)
   return
  elseif n.danger then
   n.danger=nil;n.rest=now+3;say(n,"Whew. That was close.",now)
  end
  if now<n.chat and n.visitor then
   local root=rootOf(n.visitor)
   if root and (root.Position-n.position).Magnitude<15 then
    n.mood="Talking";walk(n,n.position,dt,6,root.Position);return
   end
   n.chat=0
  end
  if n.pet and now>n.freeAt and not n.practice then drop(n,now) end
  if guild.routine(n,dt,now) then return end
  if n.lake then
   local v=n.lake
   local hour=game.Lighting.ClockTime
   local rain=workspace:GetAttribute("Weather")=="Rain"
   local cycle=math.floor(now/12+n.id*.38)%4
   local dock=n.id%2==0
   local rest=rain or hour<5 or hour>21
   local offset=rest and 0 or ({12,45,80,24})[cycle+1]
   local goal=rest and n.house or Vector3.new(v.x+math.sign(v.x)*offset,0,v.z+(dock and -1 or 1)*(cycle==2 and 5 or 14))
   n.mood=rest and (rain and "Sheltering" or "Off duty") or cycle==2 and (dock and "Checking nets" or "Watching birds") or cycle==3 and "Trading stories" or "On the trail"
   if now>(n.notice or 0) then
    n.notice=now+2
    for p in pairs(ctx.states) do
     local root=rootOf(p)
     if root and (n.position-root.Position).Magnitude<13 and now>(n.greets[p.UserId] or 0) then
      n.greets[p.UserId]=now+38;say(n,dock and "Look for fins off the pier!" or "See the wings above "..v.short.."?",now)
      n.wave=now+1.7;n.facing=root.Position
     end
    end
   end
   if now<(n.wave or 0) then n.mood="Waving";walk(n,n.position,dt,6,n.facing)
   else walk(n,goal,dt,rain and 11 or 5) end
   return
  end
  if now>(n.notice or 0) then
   n.notice=now+1
   for p in pairs(ctx.states) do
    local root=rootOf(p)
    if root and (root.Position-n.position).Magnitude<12 and now>(n.greets[p.UserId] or 0) then
     n.greets[p.UserId]=now+45
     say(n,n.pet and "Up for a friendly duel?" or "Hello, "..p.DisplayName.."!",now)
     n.wave=now+1.6;n.facing=root.Position
    end
   end
   if now>(n.social or 0) and not n.target then
    for _,o in ipairs(people) do
     if o~=n and (o.position-n.position).Magnitude<13 and not o.duel and now>(o.social or 0) and now>(o.panic or 0) then
      n.social=now+33;o.social=n.social
      say(n,"Any tracks, "..o.model.Name.."?",now);say(o,"Just past the trail!",now)
      n.rest=now+2;o.rest=n.rest;n.facing=o.position;o.facing=n.position;break
     end
    end
   end
  end
  if now<(n.wave or 0) or now<(n.rest or 0) then
   n.mood=now<(n.wave or 0) and "Waving" or "Resting"
   walk(n,n.position,dt,5,n.facing);return
  end
  if not n.reserve and now>=n.seek then
   if not available(ctx,n.target,now) or (n.target.reserved and n.target.reserved~=n) then
    n.target=nil;n.trust=nil
    local best=62
    for _,w in pairs(ctx.wild) do
     local dist=(n.position-w.position).Magnitude
     if dist<best and (not w.reserved or w.reserved==n) and available(ctx,w,now) and (w.position-n.home).Magnitude<70 then n.target=w;best=dist end
    end
    n.deadline=now+15
    if not n.target then n.seek=now+3 end
   end
   local w=n.target
   if w then
    if now>n.deadline then n.target=nil;n.trust=nil;n.seek=now+6;return end
    if (n.position-w.position).Magnitude>6 or ctx.blocked(n,flat(w.position-n.position)) then
     n.mood="Tracking";n.trust=nil;walk(n,w.position,dt,8);return
    end
    w.reserved=n;n.mood="Offering food";walk(n,n.position,dt,6,w.position)
    w.pause=now+.5;w.wanderGoal=nil;w.face=n.position;ctx.move(w,w.position,dt,true)
    if not n.trust then n.trust=now+4;say(n,"Easy, "..w.g.species..". Have a berry.",now) end
    if now>=n.trust then n.trust=nil;adopt(n,w,now) end
    return
   end
  end
  local rain=workspace:GetAttribute("Weather")=="Rain"
  if not n.goal or now>n.settle or (n.position-n.goal).Magnitude<2 then
   local a=rng:NextNumber(0,math.pi*2)
   n.goal=n.home+Vector3.new(math.sin(a),0,math.cos(a))*rng:NextNumber(6,rain and 10 or 30)
   n.settle=now+9;n.rest=now+rng:NextNumber(1,4)
   if rain then say(n,"Let's wait out this rain.",now) end
  end
  n.mood=rain and "Heading back" or n.pet and "On patrol" or "Scouting"
  walk(n,n.goal,dt,rain and 10 or n.paceBase)
 end
 function api.step(dt,now)
  guild.tick(now)
  for _,n in ipairs(people) do
   if n.lake and not ctx.wild[130+(n.routeId-8)*10] then
    local near=false
    for p in pairs(ctx.states) do
     local root=rootOf(p)
     if root and (n.home-root.Position).Magnitude<410 then near=true;break end
    end
    if not near then continue end
   end
   if n.offering and (n.offering~=n.target or n.chat>now or n.danger) then
    if n.offering.reserved==n then n.offering.reserved=nil end
    n.offering=nil
   end
   think(n,dt,now)
   if n.target and n.target.reserved==n then n.offering=n.target end
   if n.reserve then
    walk(n.reserve,n.position-n.root.CFrame.LookVector*6-n.root.CFrame.RightVector*4,dt,n.danger and 20 or 12)
   end
   n.model:SetAttribute("TeamSize",n.reserve and 2 or n.pet and 1 or 0)
   if n.pet and not n.duel and not n.practice then
    local goal=n.position-n.root.CFrame.LookVector*4+n.root.CFrame.RightVector*2
    walk(n.pet,goal,dt,n.danger and 20 or 11)
   end
   local line=n.model.Name.."   /   "..n.mood.."\n"..(now<(n.untilTime or 0) and n.words or n.pet and n.pet.g.species.."  •  Duel ready" or n.kind)
   if n.label.Text~=line then n.label.Text=line end
   n.model:SetAttribute("Mood",n.mood)
  end
 end
 return api
end
return Rangers
