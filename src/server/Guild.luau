-- Player relationships live in the existing session-locked player payload.
-- Ranger friendships, team training and barter inventories are local to a server.
local Guild={}
local V=Vector3.new
local profiles={
 {"Naturalist","Listen. Even the birds go quiet before a chase.",6},
 {"Challenger","I learn more from a close loss than an easy win.",9},
 {"Scout","Mist makes a shorter trail safer.",8},
 {"Merchant","A full pack keeps a long patrol moving.",5},
 {"Night owl","I've seen violet wings after sundown.",7},
 {"Keeper","Give the young room. Their parents are watching.",5},
 {"Scout","The sandstone ruins hide a lovely spring.",8},
 {"Merchant","I'll swap my surplus with the next patrol.",6},
 {"Challenger","A feint works wonders on a patient rival.",9},
 {"Night owl","The arena is quietest just before dawn.",7},
 {"Keeper","The herd knows this trail better than I do.",5},
 {"Naturalist","Glow marks along the water lead home.",6},
 {"Merchant","A warm meal is worth a detour up here.",6},
 {"Challenger","Take a breath between rounds.",9},
 {"Scout","Follow the banners to the fire.",8},
}
local function journal(s,id)
 local d=s.data
 d.guild=d.guild or {rep=0,contacts={}}
 local book=d.guild
 local key=tostring(id)
 book.contacts[key]=book.contacts[key] or {trust=0,visits=0,tasks=0}
 return book,book.contacts[key]
end
local function report(ctx,p,s)
 local book=s.data.guild
 local q=book and book.quest
 ctx.remote:FireClient(p,"FieldTask",q or false)
end
local function train(n)
 n.training=math.min(20,n.training+1)
 n.model:SetAttribute("Training",n.training)
 if n.pet then n.pet.model:SetAttribute("Training",n.training) end
end
function Guild.start(ctx,people,say,walk)
 local api={}
 local rng=Random.new()
 for _,n in ipairs(people) do
  local i=n.id
  if n.lake then profiles[i]={i%2==0 and "Net keeper" or "Bird watcher",i%2==0 and "The pier is the best place to spot swimmers here." or "I follow the shadows to find the biggest wings.",5} end
  n.kind=profiles[i][1];n.paceBase=profiles[i][3]
  n.region=n.lake and ctx.config.Bestiary.list[(n.routeId-2)*10+1].zone or ctx.campIds[i];n.site=ctx.camps[n.region]
  n.house=V(n.site.x-21+(i%3-1)*3,0,n.site.z+11)
  if n.lake then n.house=n.home+V(0,0,n.id%2==0 and -10 or 10) end
  n.model:SetAttribute("Residence",n.house)
  n.model:SetAttribute("Occupation",n.kind)
  n.base=V(n.site.x,0,n.site.z-15)
  if n.lake then n.base=n.home end
  n.stock=(i<=7 or i==9 or i==10) and {6,1} or {1,6}
  n.friends={};n.training=0;n.exchange=0;n.expedition=0
  n.model:SetAttribute("Personality",n.kind)
  n.model:SetAttribute("Camp",n.routeId or n.region)
 end
 for i,camp in ipairs(ctx.camps) do
  local sign=ctx.scenery["Survey_"..i]
  sign.ProximityPrompt.Triggered:Connect(function(p)
   local s=ctx.states[p]
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if not s or not s.ready or s.bond or s.duel or not root or (root.Position-sign.Position).Magnitude>13 then return end
   local q=s.data.guild and s.data.guild.quest
   if q and q.region==i and q.kind=="Supplies" and not q.ready then
    q.ready=true;report(ctx,p,s);ctx.sync(p,s,"Supplies checked. Find "..q.name.." for your reward.")
   else ctx.sync(p,s,camp.name.."  •  "..camp.family.." herd  /  "..camp.hunter.." pack") end
  end)
 end
 function api.status(p,s)
  report(ctx,p,s)
 end
 function api.record(d)
  local book,m=journal(d.s,d.n.id)
  m.last=d.hp>d.rival and "won" or d.hp==d.rival and "drew" or "lost"
  m.trust=math.min(100,m.trust+1);train(d.n)
  if not m.firstMatch then m.firstMatch=true;book.rep+=1 end
 end
 function api.dialog(n,p,words,action)
  local s=ctx.states[p]
  local book,m=journal(s,n.id)
  local g=s.data.creatures[s.data.active]
  local q=book.quest
  if action=="Quest" then
   if q and q.id~=n.id then words="Finish your assignment with "..q.name.." first."
   elseif q and q.ready then
    if not g then words="Bond with a companion, then return for your reward."
    else
     local points=m.trust>=10 and 2 or 1
     g.points+=points;m.tasks+=1;s.data.crowns=(s.data.crowns or 0)+20;m.trust+=4;book.rep+=3;m.nextTask=os.time()+120
     words="Good work! +"..points.." skill point for "..g.species..". +20 crowns and +3 reputation."
     book.quest=nil;ctx.sync(p,s)
    end
   elseif q then words=q.text
   elseif os.time()<(m.nextTask or 0) then words="Back so soon? I need another "..(m.nextTask-os.time()).."s to plan our route."
   else
    local rain=workspace:GetAttribute("Weather")=="Rain"
    local kind=(m.tasks%2==0 or rain) and "Supplies" or "Survey"
    local taskText=kind=="Supplies" and "Check the supply sign at "..n.site.name.." with R." or
     "Observe a wild "..n.site.family.." from within 14 studs near "..n.site.name.."."
    book.quest={id=n.id,name=n.model.Name,region=n.region,kind=kind,text=taskText,ready=false}
    words=taskText.." Meet me afterward."
   end
   report(ctx,p,s)
  elseif action=="Talk" then
   m.visits+=1
   if m.last then words="You "..m.last.." our last match. Ready for another?"
   elseif q and q.id==n.id then words=q.ready and "You're back! Collect your reward." or q.text
   elseif m.visits>1 then words="Good to see you again, "..p.DisplayName..". "..profiles[n.id][2]
   elseif workspace:GetAttribute("Weather")=="Rain" then words="Come under the canvas at "..n.site.name..". We can wait out the rain."
   else words=profiles[n.id][2] end
   if m.visits%3==0 and m.tasks>0 then words="You have helped me "..m.tasks.." times. I tell every new scout about you!" end
  elseif action=="Hint" and n.rival then
   words="My rival "..n.rival.model.Name.." and I train near "..n.site.name..". "..words
  elseif action=="Hint" and n.friend then
   words=words.." My friend "..n.friend.model.Name.." patrols "..n.site.name.."."
  end
  local level=m.trust>=10 and "Ally" or m.trust>=4 and "Friend" or "Acquaintance"
  ctx.remote:FireClient(p,"Ranger",{id=n.id,name=n.model.Name,pet=n.pet and n.pet.g.species,
   text=words,kind=n.kind,rep=book.rep,trust=m.trust,standing=level,rank=n.training,
   quest=book.quest and book.quest.id==n.id and (book.quest.ready and "Collect" or "Task") or "Quest"})
 end
 local function friends(a,b)
  local value=(a.friends[b.id] or 0)+1
  a.friends[b.id]=value
  if not a.friend or value>=(a.friends[a.friend.id] or 0) then
   a.friend=b;a.model:SetAttribute("Friend",b.model.Name)
  end
 end
 local function meet(a,b,now)
  friends(a,b);friends(b,a)
  a.exchange=now+29;b.exchange=a.exchange
  local spar=a.pet and b.pet and (a.lastTrade or b.lastTrade or a.kind=="Challenger" or b.kind=="Challenger")
  if a.pet and b.pet and a.lastSpar and b.lastSpar and not a.reserve and not b.reserve then
   a.pet,b.pet=b.pet,a.pet
   a.pet.trainer=a;b.pet.trainer=b
   for _,r in {a,b} do
    r.pet.model:SetAttribute("Trainer",r.model.Name);r.pet.model:SetAttribute("Training",r.training)
    r.freeAt=now+50;r.lastSpar=nil
    r.model:SetAttribute("PetTrades",(r.model:GetAttribute("PetTrades") or 0)+1)
    say(r,"I'll train "..r.pet.g.species.." this time!",now)
   end
   return
  end
  if spar and not a.lastSpar and not b.lastSpar then
   local match={a=a,b=b,next=now+1,round=0,score=0}
   a.practice=match;b.practice=match;a.lastSpar=true;b.lastSpar=true
   say(a,"Best of three, "..b.model.Name.."?",now);say(b,"You're on!",now)
  else
   a.lastSpar=nil;b.lastSpar=nil
   local k=a.stock[1]-a.stock[2]>=b.stock[1]-b.stock[2] and 1 or 2
   if a.stock[k]>0 and b.stock[3-k]>0 then
    a.stock[k]-=1;b.stock[k]+=1;a.stock[3-k]+=1;b.stock[3-k]-=1
    a.lastTrade=true;b.lastTrade=true
    say(a,k==1 and "Berries for herbs?" or "Herbs for berries?",now);say(b,"Deal. Thanks, "..a.model.Name.."!",now)
    for _,n in {a,b} do
     n.model:SetAttribute("Trades",(n.model:GetAttribute("Trades") or 0)+1)
     n.model:SetAttribute("Berries",n.stock[1]);n.model:SetAttribute("Herbs",n.stock[2])
     n.tradeUntil=now+4
    end
   end
  end
 end
 local function spar(n,dt,now)
  local d=n.practice
  local a,b=d.a,d.b
  if not a.pet or not b.pet or a.duel or b.duel or a.chat>now or b.chat>now or a.danger or b.danger then
   a.practice=nil;b.practice=nil;return false
  end
  n.mood="Practice duel"
  local other=n==a and b or a
  local center=(a.position+b.position)*.5
  walk(n,n.position,dt,5,other.position)
  walk(n.pet,center+V(n==a and -2.5 or 2.5,0,4),dt,11,other.pet.position)
  if n==a and now>=d.next then
   d.next=now+2.1;d.round+=1
   local function roll(r) return rng:NextInteger(1,30)+r.training+r.pet.g.level*.25 end
   local winner=roll(a)>roll(b) and a or b
   local loser=winner==a and b or a
   d.score+=winner==a and 1 or -1
   ctx.animate(winner.pet,now,.38,"Bite");loser.pet.model:SetAttribute("HitAt",now+.38)
   say(winner,"Point for "..winner.pet.g.species.."!",now)
   if d.round==3 then
    a.practice=nil;b.practice=nil
    local victor=d.score>0 and a or b
    train(a);train(b);train(victor)
    a.rival=b;b.rival=a
    a.model:SetAttribute("Rival",b.model.Name);b.model:SetAttribute("Rival",a.model.Name)
    say(victor,"Great match! Let's train again.",now)
    victor.model:SetAttribute("Wins",(victor.model:GetAttribute("Wins") or 0)+1)
   end
  end
  return true
 end
 local nextScan=0
 function api.tick(now)
  if now<nextScan then return end
  nextScan=now+.75
  for p,s in pairs(ctx.states) do
   local q=s.ready and s.data.guild and s.data.guild.quest
   if q and q.kind=="Survey" and not q.ready then
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root then
     for _,w in pairs(ctx.wild) do
      if w.zone==q.region and w.g.species==ctx.camps[q.region].family and (w.position-root.Position).Magnitude<14 then
       q.ready=true;report(ctx,p,s);ctx.sync(p,s,"Survey complete. Return to "..q.name..".");break
      end
     end
    end
   end
  end
  local function social(n)
   return not n.practice and not n.duel and not n.danger and not n.target and n.exchange<now and n.chat<now
  end
  for i,a in ipairs(people) do
   if not social(a) then continue end
   for j=i+1,#people do
    local b=people[j]
    if social(b) and a.region==b.region and (a.position-b.position).Magnitude<16 and not ctx.blocked(a,b.position-a.position) then
     meet(a,b,now);break
    end
   end
  end
 end
 function api.routine(n,dt,now)
  if n.lake then return false end
  if n.practice and spar(n,dt,now) then return true end
  if now<(n.tradeUntil or 0) then n.mood="Trading";walk(n,n.position,dt,5,n.friend.position);return true end
  if n.pet and now>=(n.trainAt or 0) then
   n.trainAt=now+45
   if n.stock[1]>0 then n.stock[1]-=1;train(n) end
  end
  local hour=game.Lighting.ClockTime
  local rain=workspace:GetAttribute("Weather")=="Rain"
  local night=hour<6 or hour>=21
  local home=n.base+V((n.id%3-1)*4,0,0)
  local tired=night and n.kind~="Night owl" or n.kind=="Night owl" and hour>=8 and hour<12
  local market=hour>=12 and hour<14 or hour>=18 and hour<19 or now%68<14
  if (tired or rain or market) and not n.target then
   local goal=(tired or rain) and n.house or home
   n.mood=tired and "Off duty" or rain and "Sheltering" or "Meeting patrol"
   if (goal-n.position).Magnitude<4 then
    if tired then n.mood="Sleeping" end
    n.stock[1]=math.max(2,n.stock[1]);n.stock[2]=math.max(2,n.stock[2])
   end
   walk(n,goal,dt,n.paceBase);return true
  end
  if now>=n.expedition and n.pet then
   n.expedition=now+33
   local a=rng:NextNumber(0,6.28)
   local range=n.kind=="Scout" and 66 or n.kind=="Merchant" and 20 or 37
   n.goal=n.base+V(math.cos(a)*range,0,math.sin(a)*range);n.settle=now+15
  end
  return false
 end
 return api
end
return Guild
