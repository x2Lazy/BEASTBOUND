local Research=require(script.Parent.Research)
local updateProfile=require(script.Parent.ProfileUpdate)
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local DS=game:GetService("DataStoreService"):GetDataStore("Beastbound_v2")
local Path=game:GetService("PathfindingService")
local Debris=game:GetService("Debris")
local C=require(RS:WaitForChild("BeastboundShared"):WaitForChild("Config"))
local life,eco
local Ecology=require(script.Parent.Ecology)
local B=C.Bestiary
local Instinct=require(RS.BeastboundShared.Instinct)
local Paths=require(RS.BeastboundShared.Paths)
local Hatch=require(RS.BeastboundShared.Hatch)
local Rig=require(script.Parent.Rig)
local remote=Instance.new("RemoteEvent");remote.Name="BeastboundCommand";remote.Parent=RS
local Atlas=require(RS.BeastboundShared.Atlas)
local world=Instance.new("Folder");world.Name="BeastboundRuntime";world.Parent=workspace
local rng=Random.new();local states={};local wild={};local spawn=workspace:FindFirstChildWhichIsA("SpawnLocation",true);local origin=spawn and spawn.Position or Vector3.zero
local scenery=Instance.new("Folder");scenery.Name="BeastboundScenery";scenery.Parent=workspace;require(script.Parent.World).build(origin,scenery)
local ignoreGround,ignoreWall=RaycastParams.new(),RaycastParams.new()
ignoreWall.RespectCanCollide=true;ignoreWall.IgnoreWater=true
local function refreshFilter()
 local ignore={world}
 for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignore,p.Character) end end
 ignoreGround.FilterDescendantsInstances=ignore;ignoreWall.FilterDescendantsInstances=ignore
end
refreshFilter()
local function ground(pos)
 local params=ignoreGround
 local hit=workspace:Raycast(pos+Vector3.new(0,5,0),Vector3.new(0,-120,0),params);return Vector3.new(pos.X,hit and hit.Position.Y or origin.Y,pos.Z)
end
local function gene(species)
 local a=rng:NextInteger(1,4);local b=(a+rng:NextInteger(1,3)-1)%4+1
 return {species=species,seed=rng:NextInteger(1,1000000000),element=C.Elements[a],secondary=C.Elements[b],trait=C.Traits[rng:NextInteger(1,4)],level=1,xp=0,points=0,nodes={},mastery=0}
end
local function stat(g,branch) local n=0;for i=1,14 do if g.nodes[branch..i] then n+=1 end end;return n end
local function maxhp(g) return C.Species[g.species].hp+8*(g.vitality or 0)+(g.level-1)*12+stat(g,"Defense")*8+(g.trait=="Guardian" and 15 or 0)+stat(g,"Evolution")*5+(g.path=="Dawn" and g.stage*25 or 0) end
local Tactics=require(script.Parent.Tactics)
local Techniques=require(script.Parent.Techniques)
local Moves=require(RS.BeastboundShared.Signatures)
local Party=require(script.Parent.Covenant)
local function make(g,pos,at,yaw)
 B.prepare(g)
 -- A serpent's long rear coils should extend away from the summoner.
 if at and C.Species[g.species].form=="serpent" then yaw=(yaw or 0)+math.pi end
 local r=Rig.new(g.species,C.Colors[g.element],g.seed,g);r.hp=maxhp(g);r.g=g;r.hit=0;r.energy=100;r.cd={};r.model:SetAttribute("Element",g.element);Rig.pose(r,ground(pos),yaw or 0,false,false,0)
 if at then
  r.model:SetAttribute("RiseAt",at)
  r.model:SetAttribute("Exalted",g.genes.rank>=5 or g.stage>=2)
  r.readyAt=at+Instinct[g.species].duration
 end
 r.model.Parent=world
 return r
end
local function sync(p,s,msg,periodic)
 local g=s.data.creatures[s.data.active];local r=s.r
 -- Lightweight resource updates never resend the entire collection.
 local target=s.target
 if r then
  r.model:SetAttribute("Injured",r.hp<maxhp(r.g)*.27)
  r.model:SetAttribute("Exhausted",r.energy<16)
 end
 local state={party=s.party,crowns=s.data.crowns or 0,seals=s.data.seals or {},resonance=r and math.floor(r.charge or 0) or 0,opponent=target and target.g.element,active=s.data.active,hp=r and math.floor(r.hp) or 0,maxhp=g and maxhp(g) or 0,energy=r and math.floor(r.energy) or 0,summoned=r~=nil,mode=s.mode,message=msg,cd=r and r.cd or {},saved=s.loaded,target=s.target and s.target.index,lockUntil=s.lockUntil or 0,mastery=g and g.mastery}
 if not periodic or not s.sent then
  state.creatures=s.data.creatures;state.research=Research.status(s.data);s.sent=true
 end
 state.training=s.data.training or 0
 state.order=s.order
 state.squad={}
 for i,ally in ipairs(s.allies) do
  state.squad[i]={hp=math.ceil(ally.hp),max=maxhp(ally.g),role=Moves[ally.g.species].role}
 end
 remote:FireClient(p,"State",state)
end
local Kingdom=require(script.Parent.KingdomLife)
Kingdom.build(scenery,states,sync,Rig)
local Market=require(script.Parent.Market)
Market.mount(scenery,states,remote,sync)
local Hunts=require(script.Parent.Hunts)
local function award(p,s,kind,name)
 local earned=Hunts.pay(s,kind,os.time(),B)
 remote:FireClient(p,"Loot",{name=name,earned=earned,kind=kind})
 sync(p,s)
end
local Spar=require(script.Parent.Sparring)(states,remote,award)
local function clear(s,recall)
 s.queue=nil
 local function retire(r)
  if not recall then r.model:Destroy();return end
  r.model:SetAttribute("RecallAt",workspace:GetServerTimeNow()+.12)
  r.root.CanQuery=false
  Debris:AddItem(r.model,1.15)
 end
 for _,ally in ipairs(s.allies) do retire(ally) end
 table.clear(s.allies);s.link=nil;s.anchor=nil
 if s.duel and s.duel.pvp then Spar.finish(s.duel) elseif s.duel then life.finish(s.duel,"Practice ended") end;if s.r then local r=s.r;s.runtime=s.runtime or {};s.runtime[r.g.seed]={hp=r.hp,energy=r.energy,cd=r.cd};s.lockUntil=workspace:GetServerTimeNow()+(r.hp<=0 and 30 or 10);retire(r);s.r=nil end;s.target=nil;s.mode="Follow" end
local session=game:GetService("HttpService"):GenerateGUID(false)
local function save(p,s,release)
 if not s.loaded or (s.releasing and not release) then return end
 if release then s.releasing=true end
 while s.saving do task.wait(.1) end;if not s.loaded or (s.releasing and not release) then return end;s.saving=true
 local ok,result=updateProfile(function() return DS:UpdateAsync("p"..p.UserId,function(old)
 if type(old)~="table" or old.session~=session then return nil end
 return {payload=s.ready and Party.snapshot(s) or s.data,session=release and "" or session,expires=release and 0 or os.time()+180}
 end) end);s.saving=false;if release and ok then s.loaded=false end
 if not ok then warn("Beastbound save: "..tostring(result)) elseif not result then s.loaded=false;p:Kick("Save session lost. Please rejoin.") end
end
local function setup(p)
 local s={party={},allies={},data={creatures={},active=0},mode="Follow",last=0};states[p]=s
 local ok,data=updateProfile(function() return DS:UpdateAsync("p"..p.UserId,function(old)
 if type(old)=="table" and old.session and old.session~="" and old.session~=session and (old.expires or 0)>os.time() then return nil end
 local payload=type(old)=="table" and (old.payload or old) or s.data
 if type(payload.creatures)~="table" or (#payload.creatures>0 and not payload.creatures[payload.active]) then payload=s.data end
 return {payload=payload,session=session,expires=os.time()+180}
 end) end)
 if states[p]~=s then if ok and data then s.loaded=true;s.data=data.payload;save(p,s,true) end;return end
 if ok and not data then p:Kick("Your creatures are active in another server. Try again shortly.");return end
 if not ok and not Run:IsStudio() then p:Kick("Saving unavailable. Please try again.");return end
 s.loaded=ok;if ok then s.data=data.payload end
 s.party=Party.restore(s.data)
 s.order=table.find(Tactics.orders,s.data.order) and s.data.order or "Wedge"
 Research.refresh(s.data)
 for _,g in ipairs(s.data.creatures) do B.prepare(g) end
 s.ready=true
 remote:FireClient(p,"Atlas",{ways=s.data.ways or {},relics=s.data.relics or {}})
 if life then life.status(p,s) end
 p.CharacterRemoving:Connect(function() clear(s) end);sync(p,s,ok and "Welcome to Beastbound" or "Studio test: saving unavailable")
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
Players.PlayerRemoving:Connect(function(p) local s=states[p];if s then clear(s);states[p]=nil;save(p,s,true) end end)
game:BindToClose(function() for p,s in pairs(states) do save(p,s,true) end end)
local function refreshPlate(r)
 local name=r.g.bossName and (r.g.bossName.."  •  "..(r.titanPhase or 1)) or r.boss and ((r.role=="Guardian" and r.g.species.." Guardian " or "Ancient Titan ")..(r.titanPhase or 1)) or (r.g.juvenile and "Young " or r.g.moonlit and "Moonlit " or "Wild ")..r.g.species
 r.model:SetAttribute("Injured",r.hp<r.max*.27)
 r.label.Text=string.format("%s  •  Lv. %d     %d / %d",name,r.g.level,math.ceil(r.hp),r.max)
 r.label.Text..="\n"..r.g.element.."  /  "..B.disposition(r.g).."  •  "..(r.model:GetAttribute("Activity") or "Roaming")
 r.healthFill.Size=UDim2.fromScale(math.clamp(r.hp/r.max,0,1),1)
end
local function label(r)
 local gui=Instance.new("BillboardGui")
 gui.Name="WildHealth"
 gui.Size=UDim2.fromOffset(220,48)
 gui.StudsOffsetWorldSpace=Vector3.new(0,3.1*r.scale+.75,0)
 gui.MaxDistance=r.boss and 62 or 39
 gui.AlwaysOnTop=false
 gui.LightInfluence=0
 gui.Parent=r.root
 local text=Instance.new("TextLabel",gui)
 text.Size=UDim2.fromScale(1,1)
 text.BackgroundColor3=Color3.fromHex("142932")
 text.BackgroundTransparency=.12
 text.TextColor3=r.boss and Color3.fromRGB(255,209,119) or Color3.new(1,1,1)
 text.Font=Enum.Font.GothamBold
 text.TextSize=12
 text.TextYAlignment=Enum.TextYAlignment.Top
 Instance.new("UICorner",text)
 require(game.ReplicatedStorage.BeastboundShared.Filigree).plate(text,r.boss and Color3.fromHex("F4CD86") or Color3.fromHex("81C9BD"))
 Instance.new("UIPadding",text).PaddingTop=UDim.new(0,4)
 local track=Instance.new("Frame",gui)
 track.Size=UDim2.new(1,-16,0,6)
 track.Position=UDim2.fromOffset(8,39)
 track.BackgroundColor3=Color3.fromRGB(61,42,56)
 track.BorderSizePixel=0
 local fill=Instance.new("Frame",track)
 fill.BorderSizePixel=0
 fill.BackgroundColor3=r.boss and Color3.fromRGB(245,166,62) or r.g.temper==0 and Color3.fromHex("70E8BD") or Color3.fromRGB(247,94,87)
 r.label=text
 r.healthFill=fill
 refreshPlate(r)
end
local fieldSlots={1,2,3,3,11,21,32,41,42,52,5,12,23,33,55}
local campIds={1,1,1,2,3,4,5,6,6,7,2,3,4,5,7}
local Frontier=require(script.Parent.Frontier)
local function spawnWild(i)
 if wild[i] then return end
 local event
 if Hunts.sites[i] then event=Hunts.sites[i] elseif i>=130 then event=Frontier.event(i) else event=Kingdom.encounters[i] or Ecology.spawn(i) end
 if i>=83 and not event then return end
 local slot=fieldSlots[i-68]
 local id=slot or i-8
 local zone=event and event.zone or campIds[i-68] or (i<=8 or (slot and i<=71)) and 1 or B.list[id].zone
 local info=Atlas.zones[zone]
 local species=event and event.species or i<=8 and ({"Wolf","Fox","Bear"})[(i-1)%3+1] or B.list[id].name
 local g=gene(species)
 g.level=event and event.level or ({1,1,10,15,20,30,15})[zone]+(zone==1 and 0 or (id-1)%10)
 local pos
 if event then
  pos=event.pos
  if event.title then
   local y=Atlas.sample(pos.X,pos.Z)
   pos=Vector3.new(pos.X,y,pos.Z)
   g.genes=B.genes(g);g.genes.size=event.size
   g.bossName=event.title;g.element=event.element
   g.secondary=i==251 and "Lightning" or "Nature"
  end
  if event.role=="Young" then g.juvenile=true end
  if event.role=="Moonlit" then
   g.moonlit=true;g.genes=B.genes(g);g.genes.mutation=true
   if g.genes.rank<3 then g.genes.rank=3;g.genes.rarity="Rare" end
  end
 elseif slot and zone~=1 then
  local c=Atlas.camps[zone]
  pos=Vector3.new(c.x+(i<=76 and -9 or 9),0,c.z-18)
 else
 for attempt=1,22 do
  local angle=(zone==1 and i*math.pi/4+.18 or i*2.399)+(attempt-1)*.41
  local radius=zone==1 and 68 or (zone==7 and 34 or 58+i%4*13)
  local x,z=info.x+math.cos(angle)*radius,info.z+math.sin(angle)*radius
  if slot and zone==1 then x,z=({18,-23,26})[i-68],({12,16,-19})[i-68] end
  local h,water=Atlas.sample(x,z)
  pos=Vector3.new(x,h,z)
  if water>9 and math.abs(ground(pos).Y-h)<2 and (zone==1 or Atlas.region(x,z)==zone) then break end
 end
 end
 if i==8 or (event and event.role=="Guardian") then
  g.genes=B.genes(g);g.genes.size*=1.65
  g.bossName=i==8 and "Ancient Titan" or g.species.." Guardian"
 end
 local r=make(g,pos);r.zone=zone;r.role=event and event.role;r.model:SetAttribute("Role",r.role);r.home=r.position;r.index=i;r.model:SetAttribute("WildIndex",i);r.boss=i==8 or r.role=="Guardian" or r.role=="Hunt"
 if r.boss then
  g.bossName=g.bossName or (i==8 and "Ancient Titan" or g.species.." Guardian")
  r.titanPhase=1;r.hp*=r.role=="Hunt" and 5 or 4
  r.model:SetAttribute("TitanPhase",1)
 end;r.max=r.hp;wild[i]=r;label(r)
end
for i=121,129 do spawnWild(i) end
spawnWild(250);spawnWild(251)
for i=1,117 do spawnWild(i) end
local function fx(pos,color,size)
 local element="Fire";for k,v in pairs(C.Colors) do if v==color then element=k end end
 remote:FireAllClients("Effect",{position=pos,color=color,size=size,element=element})
end
local function nearest(pos,range) local best;for _,r in pairs(wild) do local d=(r.position-pos).Magnitude;if r.hp>0 and d<range then best=r;range=d end end;return best end
local function feedback(player,r,kind,amount)
 if amount<=0 or not player or player.Parent~=Players then return end
 remote:FireClient(player,"CombatNumber",{
  position=r.position+Vector3.yAxis*(3.4*r.scale),kind=kind,amount=amount
 })
end
local function heal(p,r,amount)
 local before=r.hp
 r.hp=math.min(maxhp(r.g),before+amount)
 feedback(p,r,"Heal",r.hp-before)
end
local function receiveHit(e,damage,now)
 local before=e.hp
 e.hp=math.max(0,e.hp-damage)
 e.model:SetAttribute("HitAt",now)
 feedback(e.owner,e,(e.shieldUntil or 0)>now and "Guard" or "Taken",before-e.hp)
end
local function hurt(p,s,t,amount,assist)
 if not t or t.hp<=0 or t.bondOwner or t.trainer or s.duel or not s.r or s.r.hp<=0 or assist and not t.boss and t.hp<=t.max*.26 then return end
 local now=workspace:GetServerTimeNow()
 s.r.combatUntil=now+12
 t.bondExpiry=0
 if now<(t.mercy or 0) then return end
 local before=t.hp
 local element=(assist or s.r).g.element
 local actor=assist or s.r
 local combo,partner=Tactics.link(s,t,actor,now)
 if combo then
  amount*=1.5
  s.r.charge=math.min(100,(s.r.charge or 0)+12)
  remote:FireClient(p,"Tactic",combo.."   /   +12 resonance")
  remote:FireAllClients("Link",{a=partner.position,b=actor.position,at=t.position,
   left=C.Colors[partner.g.element],right=C.Colors[element]})
  if combo=="Steam burst" or combo=="Thunder frost" then t.slowUntil=now+2
  elseif combo=="Winter bloom" then heal(p,s.r,12)
  else t.exposeUntil=now+2 end
 end
 amount*=C.matchup(element,t.g.element)
 if assist and not t.boss then amount=math.min(amount,math.max(0,t.hp-math.ceil(t.max*.26))/1.25) end
 if amount<=0 then return end
 if not assist then s.r.charge=math.min(100,(s.r.charge or 0)+math.clamp(amount*.6,4,19)) end
 t.hp=math.max(0,t.hp-amount*((t.exposeUntil or 0)>now and 1.25 or 1))
 if t.boss and not t.mercy and t.hp<=t.max*.2 then
  t.hp=math.max(1,math.floor(t.max*.2))
  t.mercy=now+6;t.dotUntil=0;t.intent=nil;t.echo=nil
  remote:FireClient(p,"Tactic","Boss weakened • Get within 12 studs and press B to tame")
 end
 if t.boss and t.hp>0 then
  local phase=t.hp<=t.max*.3 and 3 or t.hp<=t.max*.65 and 2 or 1
  if phase>(t.titanPhase or 1) then
   t.titanPhase=phase;t.nextSkill=0
   t.model:SetAttribute("TitanPhase",phase)
   if not t.mercy then remote:FireClient(p,"Tactic",t.g.bossName.."  •  Phase "..phase) end
   fx(t.position+Vector3.yAxis,C.Colors[t.g.element],11)
  end
 end
 if not t.enemy or not t.intent and (t.retarget or 0)<now then t.enemy=actor;t.retarget=now+2.5 end
 t.model:SetAttribute("HitAt",now)
 refreshPlate(t)
 feedback(p,t,t.hp<=0 and "Finish" or "Hit",before-t.hp)
 fx(t.position+Vector3.new(0,2,0),C.Colors[element],2)
 if t.hp<=0 then
  t.model:Destroy();wild[t.index]=nil
  if s.target==t then s.target=nil end
  task.delay(t.boss and 90 or 12,function() spawnWild(t.index) end)
  award(p,s,t.boss and (t.role=="Hunt" and "Boss" or "Guardian") or "Wild",t.g.bossName or t.g.species)
 end
end
local function cast(p,s,r,a,id,now)
 local t=s.target;local k=a.kind;local selfOnly=({shield=true,heal=true,cleanse=true,energy=true,haste=true,reflect=true,retreat=true})[k]
 if now<(r.busyUntil or 0) or r.energy<a.cost or now<(r.cd[id] or 0) or (not selfOnly and (not t or t.hp<=0 or (t.position-r.position).Magnitude>a.range)) then sync(p,s,"Power unavailable: check energy, range or cooldown");return end
 r.model:SetAttribute("Aim",selfOnly and r.position or t.position)
 r.model:SetAttribute("SkillTier",a.tier or 1)
 r.busyUntil=now+.8;r.model:SetAttribute("Windup",.32);r.model:SetAttribute("CastKind",k);r.model:SetAttribute("MoveName","Cast");r.model:SetAttribute("AttackAt",now);r.energy-=a.cost;r.cd[id]=now+a.cd;r.g.mastery+=1
 local d=a.damage
 task.delay(.32,function() if s.r~=r or r.hp<=0 or s.duel or s.bond or (not selfOnly and (not t or t.hp<=0 or (t.position-r.position).Magnitude>a.range+2)) then return end
 if a.tier==11 then r.energy=math.min(100,r.energy+6)
 elseif a.tier==12 then heal(p,r,8)
 elseif a.tier==13 then r.charge=math.min(100,(r.charge or 0)+4)
 elseif a.tier==14 then r.hasteUntil=math.max(r.hasteUntil or 0,now+2.32) end
 if k=="heal" then heal(p,r,d)
 elseif k=="shield" then r.shieldUntil=now+5
 elseif k=="reflect" then r.reflectUntil=now+5
 elseif k=="cleanse" then r.slowUntil=0;r.weakUntil=0;r.exposeUntil=0;r.dotUntil=0
 elseif k=="energy" then r.energy=math.min(100,r.energy+45)
 elseif k=="haste" then r.hasteUntil=now+5
 elseif k=="retreat" then s.retreatUntil=now+2;s.target=nil;s.mode="Retreat";r.hasteUntil=now+5
 elseif k=="area" then for _,w in pairs(wild) do if (w.position-r.position).Magnitude<=a.range then hurt(p,s,w,d) end end
 else
 if k=="execute" and t.hp<t.max*.25 then d*=1.7 elseif k=="double" then d*=1.45 elseif k=="drain" then heal(p,r,d*.5) elseif k=="slow" then t.slowUntil=now+4 elseif k=="weaken" then t.weakUntil=now+5 elseif k=="expose" then t.exposeUntil=now+5 elseif k=="burn" or k=="bleed" then t.dotUntil=now+4;t.dotNext=now+1;t.dotOwner=p;t.dotDamage=d*.22 elseif k=="dash" then r.hasteUntil=now+3 elseif k=="hybrid" then local pair=r.g.element..r.g.secondary;if string.find(pair,"Fire") then t.dotUntil=now+4;t.dotNext=now+1;t.dotOwner=p;t.dotDamage=d*.25 end;if string.find(pair,"Ice") then t.slowUntil=now+5 end;if string.find(pair,"Lightning") then d*=1.3 end;if string.find(pair,"Nature") then heal(p,r,d*.4) end end
 hurt(p,s,t,d)
 end
 fx(r.position+Vector3.new(0,1,0),C.Colors[r.g.secondary],5)
 end)
end
local function release(p,s,msg)
 local q=s.bond
 if not q then return end
 if q.t.bondOwner==p then
  q.t.bondOwner=nil
  q.t.calmUntil=workspace:GetServerTimeNow()+4
 end
 s.bond=nil
 if p.Parent==Players then remote:FireClient(p,"BondEnd",msg,Research.status(s.data)) end
end
local function signalRound(p,s,q,now,result)
 local count=2+q.round+math.floor(q.rank/2)
 q.pattern={}
 for i=1,count do
  local n=rng:NextInteger(1,3)
  if i>2 and q.pattern[i-1]==n and q.pattern[i-2]==n then n=n%3+1 end
  q.pattern[i]=n
 end
 q.step=1
 s.nextBondToken=(s.nextBondToken or 0)+1
 q.token=s.nextBondToken
 local beat=.85-.065*q.rank
 local start=now+1.35
 q.open=start+beat*count
 q.close=q.open+3+count*(1.5-.14*q.rank)
 remote:FireClient(p,"Bond",{start=start,beat=beat,pattern=q.pattern,deadline=q.close,
  chance=Party.chance(q),round=q.round,limit=q.limit,stress=q.stress,token=q.token,result=result,species=q.t.g.bossName or q.t.g.species,rank=q.rank})
end
local function miss(p,s,now)
 local q=s.bond
 q.stress+=1
 if q.stress>=q.limit then release(p,s,"The beast broke away. Give it a moment.")
 else signalRound(p,s,q,now,q.stress==q.limit-1 and "Last chance" or "Trust shaken") end
end
local function checkBond(p,s,now)
 local q=s.bond
 if not q then return end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or not q.t.model.Parent or q.t.bondOwner~=p or
  q.t.hp<=0 or (root.Position-q.t.position).Magnitude>(q.range or 15) or not states[p] then
  release(p,s,"Bond interrupted")
 elseif now>q.close then miss(p,s,now) end
end
Players.PlayerRemoving:Connect(function(p)
 for _,w in pairs(wild) do if w.bondOwner==p then w.bondOwner=nil end end
end)
local function tame(p,s,root,now)
 local selected=s.target
 local t=nearest(root.Position,12)
 local function reach(v) return (v.role=="Sky" or v.role=="Water") and 25 or v.boss and 16 or 12 end
 if selected and selected.hp>0 and (selected.position-root.Position).Magnitude<=reach(selected) then t=selected end
 for _,v in pairs(wild) do
  if (not t or v.boss) and v.hp>0 and (not v.boss or v.hp<=v.max*.2) and (root.Position-v.position).Magnitude<=reach(v) and not v.bondOwner then
   if not t or (v.boss and (v==selected or not t.boss or t.hp>t.max*.2)) then t=v end
  end
 end
 if t then
  local sight=RaycastParams.new()
  sight.FilterType=Enum.RaycastFilterType.Exclude
  sight.FilterDescendantsInstances={world,p.Character}
  sight.RespectCanCollide=true;sight.IgnoreWater=true
  if workspace:Raycast(root.Position,t.root.Position-root.Position,sight) then t=nil end
 end
 if t and t.boss and (not s.r or t.hp>t.max*.2) then sync(p,s,"Summon your lead and weaken the boss to 20%");return end
 if not t or #s.data.creatures>=200 or (s.r and t.hp>t.max*.3) or (not s.r and t.g.level>3) then
  sync(p,s,#s.data.creatures>=200 and "Roster full" or "Dismiss for a beginner, or weaken a beast below 30%")
  return
 end
 if t.bondOwner or (t.calmUntil or 0)>now then sync(p,s,"This beast needs space") return end
 for owner,other in pairs(states) do
  if other.target==t and owner~=p then sync(p,s,"Another companion is fighting this beast") return end
 end
 t.bondOwner=p
 t.enemy=nil
 t.dotUntil=0
 t.intent=nil
 t.model:SetAttribute("Windup",0)
 s.target=nil
 s.mode="Follow"
 local rank=math.clamp(math.ceil(t.g.level/3)+(C.Species[t.g.species].style=="Bear" and 1 or 0),1,5)
 if t.boss then rank=5 end
 s.bond={t=t,range=reach(t)+3,limit=Research.prepare(s.data,rank),round=1,stress=0,rank=rank,token=0}
 signalRound(p,s,s.bond,now,"Watch the sequence")
end
local function completeBond(p,s,q)
  if #s.data.creatures>=200 then release(p,s,"Roster full") return end
  local t=q.t
  if not Hatch.reveal(t.g,rng,B.rarities) then return end
  t.g.points=2
  t.g.slots={"Bolt","Burst","Mend","Rush"}
  table.insert(s.data.creatures,t.g)
  local researchBonus=Research.refresh(s.data)
  s.data.crowns=(s.data.crowns or 0)+10
  if s.data.active==0 then s.data.active=1 end
  release(p,s,"Creature bonded!")
  remote:FireClient(p,"Hatch",t.g,#s.data.creatures)
  t.hp=0
  t.model:Destroy()
  wild[t.index]=nil
  task.delay(t.boss and 90 or 12,function() spawnWild(t.index) end)
  sync(p,s,"Bonded with "..t.g.species.."  •  +"..(10+researchBonus).." crowns   /   J for research")
end
local function respond(p,s,arg,now)
 checkBond(p,s,now)
 local q=s.bond
 if not Research.accept(q,arg,now) then return end
 if arg.action~=q.pattern[q.step] then miss(p,s,now) return end
 q.step+=1
 if q.step<=#q.pattern then
  remote:FireClient(p,"Step",{token=q.token,step=q.step})
 elseif q.round<3 then
  q.round+=1
  signalRound(p,s,q,now,"Trust gained")
 else
  completeBond(p,s,q)
 end
end
local function unlocked(s,id)
 return id==1 or (s.data.ways and s.data.ways[tostring(id)]==true)
end
local function atlasState(p,s)
 remote:FireClient(p,"Atlas",{ways=s.data.ways or {},relics=s.data.relics or {}})
end
local function discover(p,s,pos)
 for id,v in ipairs(Atlas.routes) do
  if not unlocked(s,id) and (pos-Vector3.new(v.x,1,v.z)).Magnitude<=18 then
   s.data.ways=s.data.ways or {}
   s.data.ways[tostring(id)]=true
   atlasState(p,s)
   sync(p,s,"Waystone discovered  •  "..v.name)
  end
 end
end
local function travel(p,s,id,now)
 if type(id)~="number" or id%1~=0 or not Atlas.routes[id] or not unlocked(s,id) then return end
 local engaged=false
 for _,w in pairs(wild) do if w.enemy and w.enemy.owner==p then engaged=true;break end end
 if (s.danger or 0)>now or s.bond or engaged or s.target or (s.r and now<(s.r.combatUntil or 0)) or now<(s.lockUntil or 0) or now<(s.trip or 0) then
  remote:FireClient(p,"Trip","Travel unavailable during combat or recovery")
  return
 end
 s.trip=now+4
 local v=Atlas.routes[id]
 local pos=Vector3.new(v.x,5,v.z)
 p.Character:PivotTo(CFrame.new(pos))
 if s.r then
  local r=s.r
  r.followGoal=nil;r.waypoints=nil;r.velocity=Vector3.zero
  Rig.pose(r,ground(pos+Vector3.new(3,0,3)),0,false,false,0)
 end
 remote:FireClient(p,"Trip",true)
 sync(p,s,v.name)
end
for i,v in ipairs(Atlas.routes) do
 local stone=scenery["Waystone_"..i]
 stone.Waypoint.Triggered:Connect(function(p)
  local s=states[p]
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not s or not s.ready or s.bond or not root or (root.Position-stone.Position).Magnitude>14 then return end
  discover(p,s,root.Position)
  atlasState(p,s)
  remote:FireClient(p,"ShowMap",i)
 end)
end
for i in ipairs(Atlas.caves) do
 local chest=scenery["Cache_"..i]
 chest.ProximityPrompt.Triggered:Connect(function(p)
  local s=states[p]
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not s or not s.ready or not root or (root.Position-chest.Position).Magnitude>12 or s.bond then return end
  local g=s.data.creatures[s.data.active]
  if not g then sync(p,s,"Bond with a beast before claiming a relic") return end
  s.data.relics=s.data.relics or {}
  if s.data.relics[tostring(i)] then sync(p,s,"You already recovered this relic") return end
  s.data.relics[tostring(i)]=true
  g.points+=1
  atlasState(p,s)
  sync(p,s,"Relic recovered  •  +1 skill point for "..g.species)
 end)
end
local function react(p,s,r,key,now)
 if type(key)~="string" or not C.Reactions[key] or not r or r.hp<=0 then return end
 local a=C.Reactions[key]
 if (r.cd[key] or 0)>now or (r.reactionUntil or 0)>now or r.energy<a.cost then return end
 local t=s.target
 if key=="Ultimate" then
  if (r.charge or 0)<100 or not t or t.bondOwner or t.trainer or t.hp<=0 or (t.position-r.position).Magnitude>38 then
   sync(p,s,"Build 100 resonance and target a nearby beast");return
  end
  if workspace:Raycast(r.root.Position,t.root.Position-r.root.Position,ignoreWall) then return end
  r.charge=0;r.busyUntil=now+.95;r.model:SetAttribute("MoveName","Ultimate");r.model:SetAttribute("Windup",.78);r.model:SetAttribute("AttackAt",now)
  remote:FireAllClients("Surge",{source=r.root,aim=t.root,color=C.Colors[r.g.element],element=r.g.element})
  task.delay(.78,function()
   if s.r~=r or s.duel or s.bond or s.target~=t or r.hp<=0 or t.hp<=0 or t.bondOwner or t.trainer or (r.position-t.position).Magnitude>42 then return end
   if workspace:Raycast(r.root.Position,t.root.Position-r.root.Position,ignoreWall) then return end
   fx(t.position+Vector3.yAxis,C.Colors[r.g.element],13)
   hurt(p,s,t,54+C.Species[r.g.species].damage*2+stat(r.g,"Offense")*3)
  end)
 end
 r.energy-=a.cost;r.cd[key]=now+a.cd*(key=="Dodge" and (1-.025*(r.g.agility or 0)) or 1)
 r.reaction=key;r.reactionUntil=now+a.window
 r.model:SetAttribute("Reaction",key);r.model:SetAttribute("ReactAt",now)
 if key=="Dodge" then
  r.dodgeGoal=nil;local right=r.root.CFrame.RightVector
  for _,dir in {right,-right} do
   local goal=r.position+dir*6
   if not workspace:Raycast(r.root.Position,dir*7,ignoreWall) and math.abs(ground(goal).Y-r.position.Y)<1.4 then
    r.dodgeGoal=goal;r.model:SetAttribute("DodgeSide",dir==right and 1 or -1);break
   end
  end
 end
 sync(p,s,nil,true)
end
remote.OnServerEvent:Connect(function(p,cmd,arg)
 local s=states[p];local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if not s or not s.ready or not root or not hum or hum.Health<=0 or type(cmd)~="string" then return end
 local now=workspace:GetServerTimeNow()
 if s.bond and cmd=="CancelBond" then release(p,s,"Bond released");return end
 if now-s.last<(s.bond and .065 or .15) then return end;s.last=now;local g=s.data.creatures[s.data.active];local r=s.r
 if s.bond then
  if cmd=="Respond" then respond(p,s,arg,now)
  elseif cmd=="Bind" then
   checkBond(p,s,now)
   local success=Party.roll(s.bond,arg,now,rng)
   if success then completeBond(p,s,s.bond)
   elseif success==false then release(p,s,"The bond slipped away. Try again in 4 seconds.") end
  end
  return
 end
 if cmd=="Rations" and type(arg)=="boolean" and s.data.research then
  s.data.research.enabled=arg;sync(p,s);return
 end
 if cmd=="Charm" and g and not s.duel and type(arg)=="string" then
  local cost=({None=0,Bell=0,Sun=3,Prism=7})[arg]
  local count=0
  for _ in pairs(s.data.seals or {}) do count+=1 end
  if not cost or count<cost then sync(p,s,"Collect more gate seals first.");return end
  g.charm=arg
  if r then r.model:SetAttribute("Charm",arg) end
  sync(p,s,"Companion charm updated.");return
 end
 if cmd=="Buy" then Market.buy(p,s,arg,maxhp,sync,remote);return end
 if r and now<(r.readyAt or 0) and cmd~="Sync" then return end
 if s.duel and s.duel.pvp then
  if cmd=="SparMove" then Spar.choose(p,s.duel,arg,now) end
  return
 end
 if cmd=="Spar" then Spar.queue(p,s,now);return end
 if cmd=="Train" and not s.duel then
  if not r and Hunts.train(s.data,arg) then sync(p,s) else sync(p,s,"Recall your party and check training points") end
  return
 end
 if cmd=="Ranger" then life.command(p,s,root,arg,now);return end
 if s.duel then return end
 if cmd=="Formation" then
  if type(arg)=="string" and table.find(Tactics.orders,arg) then
   s.order=arg;s.data.order=arg;s.anchor=nil
   if r then r.followGoal=nil end
   sync(p,s,arg.." formation",true)
  end
  return
 end
 if cmd=="React" then react(p,s,r,arg,now);return end
 if cmd=="Evolve" and g and not r and g.level>=15 and not g.path and (arg=="Dawn" or arg=="Dusk") then
  g.path=arg;B.prepare(g);sync(p,s,"Evolved into "..B.title(g));return
 end
 if cmd=="Sync" then if life then life.status(p,s) end;atlasState(p,s);sync(p,s);return
 elseif cmd=="Travel" then travel(p,s,arg,now);return
 elseif cmd=="Party" then
  local msg=Party.toggle(s,arg)
  if msg then sync(p,s,msg) end
  return
 elseif cmd=="Summon" then
  if not g then sync(p,s,"Tame a wild creature first!");return end
  if now<(s.lockUntil or 0) or (r and now<(r.combatUntil or 0)) then sync(p,s,"Combat lockout active");return end
  if r then remote:FireClient(p,"Recall");clear(s,true) else
   local yaw=math.atan2(-root.CFrame.LookVector.X,-root.CFrame.LookVector.Z)
   -- Only accept a horizontal heading. The server picks all spawn positions.
   if type(arg)=="number" and math.abs(arg)<=math.pi then yaw=arg end
   local start=now+.24
   -- Fan out in the player's view. Never project through a solid wall.
   local reserved={}
   local function entry(slot)
    local side=slot%2==0 and 1 or -1
    local row=math.ceil(slot/2)
    local best,bestScore=root.Position,-1
    -- Try the front arc first, then its flanks. Keep a fallback for tight rooms.
    for _,turn in {0,1,-1,2,-2,3,-3,4,-4,5,-5,6} do
     local angle=yaw+side*(row*.49+turn*math.pi/6)
     local delta=Vector3.new(-math.sin(angle),0,-math.cos(angle))*15
     local hit=workspace:Raycast(root.Position,delta,ignoreWall)
     if hit then delta=delta.Unit*math.max(0,hit.Distance-2.5) end
     local candidate=root.Position+delta
     local spacing=delta.Magnitude
     for _,point in reserved do spacing=math.min(spacing,(point-candidate).Magnitude) end
     if spacing>bestScore and math.abs(ground(candidate).Y-root.Position.Y+3)<3 then
      best,bestScore=candidate,spacing
      if spacing>=6.5 and delta.Magnitude>11 then break end
     end
    end
    table.insert(reserved,best)
    return best
   end
   s.r=make(g,entry(0),start,yaw)
   s.r.model:SetAttribute("LeadSeal",true)
   s.r.owner=p;s.gap=math.clamp(s.r.scale*3.6,6,9)
   s.anchor=nil
   local old=s.runtime and s.runtime[g.seed]
   if old then
    s.r.hp=old.hp>0 and math.min(old.hp,maxhp(g)) or maxhp(g)*.35
    s.r.energy=old.energy;s.r.cd=old.cd
   end
   for i,index in ipairs(s.party) do
    local ally=make(s.data.creatures[index],entry(i),start+i*.17,yaw)
    s.gap=math.max(s.gap,math.min(9,ally.scale*3.6))
    ally.owner=p;ally.nextAssist=ally.readyAt+.48*i
    s.allies[i]=ally
   end
   remote:FireClient(p,"Arrival",#s.allies,Instinct[g.species].medium)
   sync(p,s,"Formation summoned  •  "..(1+#s.allies).." / 5")
   return
  end
 elseif cmd=="Select" and type(arg)=="number" and arg%1==0 and s.data.creatures[arg] and not r and now>=(s.lockUntil or 0) then
  local slot=table.find(s.party,arg)
  if slot then s.party[slot]=s.data.active end
  s.data.active=arg
 elseif cmd=="Skill" or cmd=="Equip" then
  if r or s.duel or not Paths.edit(s.data,cmd,arg) then
   sync(p,s,"Check your points and prerequisites, then recall your formation.")
   return
  end
 elseif cmd=="Tame" then tame(p,s,root,now)
 elseif r then
  if cmd=="Attack" then local chosen=type(arg)=="number" and wild[arg];s.target=chosen and chosen.hp>0 and (chosen.position-root.Position).Magnitude<65 and chosen or nearest(root.Position,65);s.mode="Attack"
  elseif cmd=="Follow" or cmd=="Defend" or cmd=="Retreat" then s.target=nil;s.mode=cmd;r.followGoal=nil;if cmd=="Retreat" then s.retreatUntil=now+2;r.hasteUntil=now+1.6 end
  elseif cmd=="Power" and type(arg)=="string" and table.find(g.slots or {"Bolt","Burst","Mend","Rush"},arg) and g.nodes[arg] and Paths.node(g,arg) then cast(p,s,r,Paths.node(g,arg),arg,now)
  elseif cmd=="Power" and type(arg)=="string" and table.find(g.slots or {"Bolt","Burst","Mend","Rush"},arg) and C.Powers[arg] then local a=table.clone(C.Powers[arg]);a.kind=arg=="Mend" and "heal" or arg=="Burst" and "area" or arg=="Rush" and "dash" or "strike";if arg=="Mend" then a.damage=35 end;cast(p,s,r,a,arg,now) end
 end;sync(p,s)
end)
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function blocked(r,delta)
 local params=ignoreWall
 return workspace:Raycast(r.position+Vector3.new(0,1.5,0),delta,params)~=nil
end
local function move(r,goal,dt,attack)
 if not attack and not r.velocity and (goal-r.position).Magnitude<.2 then return end
 local delta=flat(goal-r.position);local now=workspace:GetServerTimeNow();local speed=C.Species[r.g.species].speed*(1+.03*(r.g.speed or 0))*((r.slowUntil or 0)>now and .5 or 1)*((r.hasteUntil or 0)>now and 1.5 or 1);if r.pace then speed=r.pace elseif not r.owner and not r.enemy and not r.chasing then speed*=.36 end; local desired=delta.Magnitude>1.2 and delta.Unit*math.min(speed,delta.Magnitude*4) or Vector3.zero
 local wandering=r.trail and not attack and not r.enemy and not r.chasing and not r.claimed and not r.trainer and r.activity==r.trail.state
 local easing=wandering and (r.role=="Sky" and 2.1 or r.role=="Water" and 2.8 or 5) or 10
 easing*=1+.05*(r.g.agility or 0)
 r.velocity=(r.velocity or Vector3.zero):Lerp(desired,1-math.exp(-easing*dt));if delta.Magnitude<1.2 then r.velocity=Vector3.zero end;local step=r.velocity*dt;if step.Magnitude>delta.Magnitude then step=delta end;local pos=r.position;local yaw=r.yaw
 if r.role=="Water" or r.role=="Sky" then pos=Frontier.advance(r,step,dt,now)
 elseif step.Magnitude>.01 and not blocked(r,step.Unit*(step.Magnitude+1.1)) then local nextPos=ground(pos+step);if math.abs(nextPos.Y-pos.Y)<2 then pos=Vector3.new(nextPos.X,pos.Y+(nextPos.Y-pos.Y)*(1-math.exp(-15*dt)),nextPos.Z) end end
 if wandering and r.velocity.Magnitude>.2 then desired=r.velocity end
 if attack and r.face then local f=flat(r.face-pos);if f.Magnitude>.1 then desired=f end end
 if desired.Magnitude>.1 then local target=math.atan2(-desired.X,-desired.Z);local diff=math.atan2(math.sin(target-yaw),math.cos(target-yaw));yaw+=diff*(1-math.exp(-(wandering and 5 or 12)*(1+.05*(r.g.agility or 0))*dt)) end
 Rig.pose(r,pos,yaw,flat(pos-r.position).Magnitude>.01,attack,dt)
end
local function route(r,goal)
 if r.role=="Water" or r.role=="Sky" then return goal end
 local time=os.clock()
 if r.clearGoal and time<(r.clearTime or 0) and (goal-r.clearGoal).Magnitude<2 then return goal end
 local delta=flat(goal-r.position);if delta.Magnitude<1 then return goal end
 if not blocked(r,delta) then r.waypoints=nil;r.pathGoal=nil;r.clearGoal=goal;r.clearTime=time+.25;return goal end
 if not r.pathBusy and os.clock()-(r.pathTime or 0)>1 and (not r.pathGoal or flat(goal-r.pathGoal).Magnitude>5 or not r.waypoints) then
 r.pathBusy=true;r.pathTime=os.clock();r.pathGoal=goal;local start=r.position;task.spawn(function() local path=Path:CreatePath({AgentRadius=2,AgentHeight=4,AgentCanJump=false});local ok=pcall(function() path:ComputeAsync(start+Vector3.new(0,2,0),goal+Vector3.new(0,2,0)) end);if r.model.Parent and r.pathGoal==goal and ok and path.Status==Enum.PathStatus.Success then r.waypoints=path:GetWaypoints();r.wp=2 end;r.pathBusy=false end)
 end
 local w=r.waypoints and r.waypoints[r.wp];while w and flat(w.Position-r.position).Magnitude<1.8 do r.wp+=1;w=r.waypoints[r.wp] end;if w then return w.Position end;r.waypoints=nil;return r.position
end
local profiles={
 Wolf={name="Fang rush",range=10,radius=4.5,wind=.93,rest=6,notice=16},
 Fox={name="Ember feint",range=16,radius=4,wind=1.1,rest=5,notice=13},
 Bear={name="Quake",range=7,radius=8,wind=1.45,rest=8,notice=12}
}
local function animate(r,now,duration,action)
 r.model:SetAttribute("MoveName",action)
 r.model:SetAttribute("Windup",duration)
 r.model:SetAttribute("AttackAt",now)
end
local function stalk(r,target,dt,margin)
 local d=flat(target.position-r.position)
 if d.Magnitude>margin then
  move(r,route(r,target.position),dt,false)
 else
  r.face=target.position
  move(r,r.position,dt,true)
 end
end
local function companion(p,s,r,t,dt,now)
 local species=C.Species[r.g.species].style
 local distance=(t.position-r.position).Magnitude
 if now<(r.busyUntil or 0) then stalk(r,t,dt,100) return end
 local special=now>=(r.nextSkill or 0) and r.energy>=12
 local moveDef=Moves[r.g.species]
 local reach=special and moveDef.range or 4.3
 if t.role=="Water" or t.role=="Sky" then reach=math.max(reach,special and 27 or 12) end
 if distance>reach or blocked(r,flat(t.position-r.position)) then
  move(r,route(r,t.position),dt,false) return
 end
 stalk(r,t,dt,100)
 if now-r.hit<1.15 then return end
 r.hit=now
 local wind=special and moveDef.wind or .31
 if special then
  r.model:SetAttribute("Aim",t.position)
  r.nextSkill=now+moveDef.rest
  r.energy-=12
  remote:FireClient(p,"SkillCue",{text=moveDef.name,species=species})
 end
 animate(r,now,wind,special and species or "Bite")
 r.busyUntil=now+wind+.36
 task.delay(wind,function()
  if s.r~=r or s.duel or s.bond or s.target~=t or r.hp<=0 or t.hp<=0 or t.bondOwner or (r.position-t.position).Magnitude>reach+2 or blocked(r,flat(t.position-r.position)) then return end
  local d=C.Species[r.g.species].damage+(r.g.path=="Dusk" and r.g.stage*4 or 0)+stat(r.g,"Offense")*2
  if special then
   Techniques.strike(p,s,r,t,d*1.4,nil,hurt,heal,wild,blocked,flat)
  else hurt(p,s,t,d) end
 end)
end
local function roam(w,dt,now)
 if now<(w.pause or 0) then return end
 if not w.wanderGoal then
  local angle=rng:NextNumber(0,math.pi*2)
  local step=rng:NextNumber(5,w.g.species=="Bear" and 10 or 16)
  w.wanderGoal=w.home+Vector3.new(math.sin(angle),0,math.cos(angle))*step
  w.wanderUntil=now+5
 end
 if flat(w.wanderGoal-w.position).Magnitude<1.6 or now>w.wanderUntil then
  w.wanderGoal=nil
  w.pause=now+rng:NextNumber(2,6)
  return
 end
 move(w,route(w,w.wanderGoal),dt,false)
end
local function wildStep(w,dt,now)
 if w.bondOwner or now<(w.mercy or 0) then return end
 if (w.dotUntil or 0)>now and now>=(w.dotNext or 0) then
  w.dotNext=now+1
  local owner=states[w.dotOwner]
  if owner and owner.r then hurt(w.dotOwner,owner,w,w.dotDamage) end
 end
 if w.hp<=0 then return end
 local species=C.Species[w.g.species].style
 local profile=profiles[species]
 local e=w.enemy
 if e and (not Tactics.available(states[e.owner],e,now) or (e.position-w.home).Magnitude>39) then
  w.echo=nil;w.enemy=nil;w.intent=nil;w.wanderGoal=w.home;w.wanderUntil=now+6;w.pause=0;e=nil
 end
 if not e and now>=(w.scan or 0) then
  w.scan=now+.4
  if now>=(w.calmUntil or 0) and w.activity~="Sleeping" and not w.trainer and not w.claimed then
   e=Tactics.nearest(w,states,B.radius(w.g),now,blocked)
  end
  w.enemy=e
 end
 if not e then
  if not life.react(w,dt,now) and not eco.move(w,dt) then roam(w,dt,now) end
  return
 end
 w.chasing=nil
 if states[e.owner] and (states[e.owner].bond or states[e.owner].duel) then w.enemy=nil;w.intent=nil;return end
 local q=w.intent
 if q then
  if now<q.at then return end
  w.intent=nil
  w.recover=now+(q.special and 1 or .55)
  if q.special and w.g.bossName~="Azuron" then fx(q.center+Vector3.yAxis,C.Colors[w.g.element],q.radius) end
  if q.target~=e or blocked(w,flat(e.position-w.position)) then return end
  if (e.position-q.center).Magnitude>q.radius then
   if e.reaction=="Dodge" and (e.reactionUntil or 0)>now then remote:FireClient(e.owner,"Tactic","Evaded") end
   return
  end
  local player=states[e.owner]
  if e.isPlayer then
   local before=e.hum.Health
   local damage=(w.boss and 15 or 6)*(q.special and 1.4 or 1)*((w.weakUntil or 0)>now and .6 or 1)
   if player.order=="Circle" and player.r and (player.r.position-e.position).Magnitude<=14 then damage*=.58 end
   e.hum:TakeDamage(damage)
   feedback(e.owner,e,"Taken",before-e.hum.Health)
   return
  end
  local reaction=(e.reactionUntil or 0)>now and e.reaction
  if reaction=="Dodge" then
   remote:FireClient(e.owner,"Tactic","Evaded");return
  elseif reaction=="Counter" and player and player.r==e then
   e.reactionUntil=0;e.charge=math.min(100,(e.charge or 0)+24)
   w.recover=now+1.5
   remote:FireClient(e.owner,"Tactic","Perfect counter   /   +24 resonance")
   hurt(e.owner,player,w,20+C.Species[e.g.species].damage);return
  end
  local damage=math.max(3,(w.boss and 22 or 9)-stat(e.g,"Defense"))
  damage*=C.matchup(w.g.element,e.g.element)
  if reaction=="Guard" then damage*=.22;e.charge=math.min(100,(e.charge or 0)+12) end
  damage*=((w.weakUntil or 0)>now and .6 or 1)*((e.shieldUntil or 0)>now and .4 or 1)
  if q.special and reaction~="Guard" then
   damage=Techniques.wild(w,e,damage,now)
  end
  receiveHit(e,damage,now)
  if player and e~=player.r then
   e.model:SetAttribute("Injured",e.hp<maxhp(e.g)*.27)
   if e.hp<=0 then
    e.model:Destroy()
    sync(e.owner,player,e.g.species.." exhausted  •  Recall to regroup",true)
   end
  end
  local s=states[e.owner]
  if s and s.r==e and (e.reflectUntil or 0)>now then hurt(e.owner,s,w,damage*.6) end
  return
 end
 if now<(w.recover or 0) then return end
 local distance=(e.position-w.position).Magnitude
 local moveDef=Moves[w.g.species]
 local special=now>=(w.nextSkill or 0) or w.echo==true
 if species=="Fox" and not special and distance<5 and now>(w.evade or 0) then
  w.evade=now+4
  local side=flat(e.position-w.position)
  if side.Magnitude>.1 then w.flank=e.position+side.Unit:Cross(Vector3.yAxis)*7;w.flankUntil=now+.55 end
 end
 if now<(w.flankUntil or 0) then move(w,route(w,w.flank),dt,false) return end
 if distance>((w.role=="Water" or w.role=="Sky") and (special and 22 or 12) or special and moveDef.range or 4.4) or blocked(w,flat(e.position-w.position)) then
  move(w,route(w,e.position),dt,false) return
 end
 stalk(w,e,dt,100)
 if now-w.hit<(w.echo and .85 or w.titanPhase==3 and 1.1 or 1.5) then return end
 local wind=special and (w.echo and .78 or math.max(profile.wind,moveDef.wind)) or .49
 local center=special and e.position or w.position
 local radius=special and moveDef.radius or 5.5
 if special and w.boss and w.titanPhase then
  center=e.position;radius=w.titanPhase==3 and 9 or 6
 end
 w.intent={at=now+wind,target=e,center=center,radius=radius,special=special}
 w.hit=now
 e.combatUntil=now+12
 local state=states[e.owner]
 state.danger=now+6
 if state.r then state.r.combatUntil=now+12 end
 if state.r and not state.target and (state.mode=="Defend" or state.order=="Assault" and state.mode~="Retreat") then state.target=w end
 w.model:SetAttribute("Aim",center)
 animate(w,now,wind,special and species or "Bite")
 if special then
  local name=moveDef.name
  if w.boss and w.titanPhase then
   name=w.titanPhase==3 and "Tempest" or "Twin quake"
   if w.echo then w.echo=nil;name="Aftershock" else w.echo=true end
  end
  local site=Hunts.sites[w.index]
  if site then name=site.move..(w.echo and "" or " • Echo") end
  w.nextSkill=now+(w.titanPhase==3 and 3.5 or moveDef.rest)
  remote:FireClient(e.owner,"Warning",{at=now+wind,center=center,radius=radius,species=species,targetKind=e.isPlayer and "Player" or state.r==e and "Lead" or "Ally",name=name.." → "..(e.isPlayer and "You" or e.g.species)})
 end
end
local context={award=award,
 spawnWild=spawnWild,camps=Atlas.camps,campIds=campIds,scenery=scenery,
 world=world,states=states,wild=wild,move=move,route=route,blocked=blocked,ground=ground,
 remote=remote,sync=sync,animate=animate,refresh=refreshPlate,config=C,rig=Rig,fx=fx,
}
eco=Ecology.start(context)
life=require(script.Parent.Rangers).start(context)
-- Flank the lead. Cancel queued assists on recall, duel, command change or bond.
local function escort(p,s,root,dt,now)
 local target=s.target
 local fighting=target and target.hp>0 and not target.bondOwner and not target.trainer and
  (target.position-root.Position).Magnitude<80 and not s.bond and not s.duel
 for i,a in ipairs(s.allies) do
  if a.hp<=0 or now<a.readyAt then continue end
  local goal=s.anchor*Tactics.offset(s.order,i+1,#s.allies+1,s.gap)
  local def=Moves[a.g.species]
  local radius=math.max(s.gap*.84,s.order=="Spread" and 8 or s.order=="Assault" and 5.2 or 6)
  if now<(a.busyUntil or 0) and fighting then stalk(a,target,dt,100);continue end
  if fighting then
   local side=flat(root.Position-target.position)
   local dir=side.Magnitude>.1 and side.Unit or Vector3.zAxis
   local angle=(i%2==0 and 1 or -1)*(i<=2 and 1.16 or 2.48)
   goal=target.position+CFrame.Angles(0,angle,0):VectorToWorldSpace(dir)*radius
   a.face=target.position
  end
  -- A little separation keeps blocked paths from stacking the group.
  for _,other in ipairs(s.allies) do
   if other~=a and other.hp>0 then
    local away=flat(a.position-other.position)
    if away.Magnitude<3.6 and away.Magnitude>.01 then goal+=away.Unit*(3.6-away.Magnitude) end
   end
  end
  if fighting then
   local away=flat(a.position-s.r.position)
   local desired=math.min(7,(a.scale+s.r.scale)*1.85)
   if away.Magnitude<desired and away.Magnitude>.01 then goal+=away.Unit*(desired-away.Magnitude) end
  end
  if (a.position-goal).Magnitude>100 then
   a.velocity=Vector3.zero;a.waypoints=nil
   Rig.pose(a,ground(goal),a.yaw,false,false,dt)
  elseif (goal-a.position).Magnitude>2 then move(a,route(a,goal),dt,false)
  elseif fighting then stalk(a,target,dt,100)
  elseif a.velocity then a.velocity=nil;Rig.pose(a,a.position,a.yaw,false,false,dt) end
  if fighting and now>=a.nextAssist and now>=(s.assistAt or 0) and (a.position-target.position).Magnitude<radius+2.5
    and (target.boss or target.hp>target.max*.3) and not blocked(a,flat(target.position-a.position)) then
   -- Companions rotate learned slots while retaining their species role.
   local options={}
   for _,id in ipairs(a.g.slots or {}) do
    if a.g.nodes[id] then table.insert(options,Paths.node(a.g,id)) end
   end
   local power
   if #options>0 then
    a.rotation=(a.rotation or 0)%#options+1
    power=options[a.rotation]
   end
   a.nextAssist=now+def.rest*(s.order=="Assault" and .78 or 1)
   s.assistAt=now+.58;a.busyUntil=now+def.wind+.18
   a.model:SetAttribute("Aim",target.position)
   animate(a,now,def.wind,C.Species[a.g.species].style)
   task.delay(def.wind,function()
    if a.hp<=0 or s.allies[i]~=a or not s.r or s.r.hp<=0 or s.duel or s.bond or s.target~=target or target.hp<=0 or
      target.trainer or target.bondOwner or (a.position-target.position).Magnitude>radius+3 or blocked(a,flat(target.position-a.position)) then return end
    local weakest=s.r
    for _,ally in s.allies do
     if ally.hp>0 and ally.hp/maxhp(ally.g)<weakest.hp/maxhp(weakest.g) then weakest=ally end
    end
    if def.role=="Ward" then weakest.shieldUntil=workspace:GetServerTimeNow()+2.2
    elseif def.role=="Mend" then heal(p,weakest,math.ceil(maxhp(weakest.g)*.09))
    elseif def.role=="Expose" then target.exposeUntil=workspace:GetServerTimeNow()+1.8 end
    local damage=C.Species[a.g.species].damage*(def.role=="Strike" and .68 or .42)
    if power then
     local k=power.kind
     local stamp=workspace:GetServerTimeNow()
     if k=="heal" or k=="drain" then heal(p,weakest,math.ceil(power.damage*.35))
     elseif k=="shield" or k=="reflect" then weakest.shieldUntil=stamp+2
     elseif k=="energy" then s.r.energy=math.min(100,s.r.energy+7)
     elseif k=="cleanse" then weakest.dotUntil=0;weakest.slowUntil=0;weakest.weakUntil=0
     elseif k=="slow" then target.slowUntil=stamp+2
     elseif k=="weaken" then target.weakUntil=stamp+2
     elseif k=="expose" then target.exposeUntil=stamp+2
     elseif k=="retreat" or k=="haste" then weakest.hasteUntil=stamp+2
     else damage+=power.damage*.22 end
    end
    Techniques.strike(p,s,a,target,damage,a,hurt,heal,wild,blocked,flat)
   end)
  end
 end
end
local elapsed=0;local ticktime=0
Run.Heartbeat:Connect(function(dt) elapsed+=dt;ticktime+=dt;if elapsed<.033 then return end;dt=math.min(elapsed,.2);elapsed=0;local now=workspace:GetServerTimeNow()
 refreshFilter()
 Frontier.tick(states,wild,spawnWild,now)
 eco.tick(now)
 life.step(dt,now)
 for p,s in pairs(states) do Tactics.avatar(p,s);if s.duel then if s.duel.pvp and not Spar.valid(s.duel,now) then Spar.finish(s.duel) end;continue end;local r=s.r;local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");checkBond(p,s,now);if ticktime>=.5 and root and s.ready then discover(p,s,root.Position) end;if r and root then
 if now<(r.readyAt or 0) then continue end
 if not s.anchor or (root.Position-s.anchor.Position).Magnitude>2.8 or s.anchor.LookVector:Dot(root.CFrame.LookVector)<.64 then
  s.anchor=root.CFrame;r.followGoal=nil
 end
 escort(p,s,root,dt,now)
 r.energy=math.min(100,r.energy+8*dt);if r.g.trait=="Regenerator" then r.hp=math.min(maxhp(r.g),r.hp+dt) end;local t=s.target;if s.mode=="Defend" and (not t or t.hp<=0) then for _,w in pairs(wild) do if w.enemy and w.enemy.owner==p then s.target=w;break end end;t=s.target end
 if r.dodgeGoal and r.reaction=="Dodge" and now<r.reactionUntil then
  r.pace=24;r.face=t and t.position;move(r,r.dodgeGoal,dt,t~=nil);r.pace=nil
 elseif t and t.hp>0 and not t.bondOwner and (t.position-root.Position).Magnitude<80 then
  companion(p,s,r,t,dt,now)
 else
  s.target=nil
  if s.mode=="Retreat" and now>=(s.retreatUntil or 0) then s.mode="Follow" end
  local goal=r.followGoal
  if s.mode=="Retreat" and now<(s.retreatUntil or 0) then
   goal=root.Position-root.CFrame.LookVector*8
   r.followGoal=nil
  end
  if not goal or (s.mode~="Retreat" and (root.Position-(r.followAnchor or root.Position)).Magnitude>5) then r.followAnchor=root.Position;goal=s.anchor*Tactics.offset(s.order,1,#s.allies+1,s.gap);r.followGoal=goal end;if (goal-r.position).Magnitude>90 then r.velocity=Vector3.zero;r.waypoints=nil;Rig.pose(r,ground(goal),r.yaw,false,false,dt) else move(r,route(r,goal),dt,false) end end
 if r.hp<=0 then clear(s);remote:FireClient(p,"Loot",{kind="Rest",name=r.g.bossName or r.g.species});sync(p,s) elseif ticktime>=.5 then sync(p,s,nil,true) end end end
 -- Distant creatures retain needs and activities, but route at a lower rate.
 for _,w in pairs(wild) do
  if now>=(w.checkDistance or 0) then
   w.checkDistance=now+.85+(w.index%9)*.05
   w.distant=true
   for p in pairs(states) do
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root and (root.Position-w.position).Magnitude<145 then w.distant=false;break end
   end
  end
  w.elapsed=(w.elapsed or 0)+dt
  if not w.distant or w.enemy or w.chasing or w.claimed or w.elapsed>=.13 then
   wildStep(w,math.min(.2,w.elapsed),now);w.elapsed=0
  end
 end
 if ticktime>=.5 then
  for p,s in pairs(states) do
   if s.ready and not s.r and s.lockUntil and now>=s.lockUntil then
    s.lockUntil=nil;sync(p,s,nil,true)
   end
  end
  ticktime=0
 end
end)
task.spawn(function() while task.wait(90) do for p,s in pairs(states) do task.spawn(save,p,s) end end end)

-- The shared clock drives cloud cover, light and the client's local rain.
local lighting=game:GetService("Lighting")
local clouds=Instance.new("Clouds",workspace.Terrain)
local season=Random.new()
local function weather(name)
 local storm=name=="Rain"
 workspace:SetAttribute("Weather",name)
 local function transition(obj,values)
  game:GetService("TweenService"):Create(obj,TweenInfo.new(7),values):Play()
 end
 transition(clouds,{Cover=storm and .89 or name=="Mist" and .61 or .32,Density=storm and .85 or .34})
 transition(lighting:FindFirstChildOfClass("Atmosphere"),{Density=storm and .36 or name=="Mist" and .46 or .22,Haze=storm and 2.6 or 1.15})
 workspace.GlobalWind=Vector3.new(storm and 30 or 8,0,storm and 12 or 4)
end
task.spawn(function()
 local name="Clear"
 while true do
  weather(name)
  task.wait(season:NextInteger(80,145))
  name=name=="Clear" and (season:NextNumber()<.62 and "Rain" or "Mist") or "Clear"
 end
end)
local epoch=workspace:GetServerTimeNow()
task.spawn(function()
 while task.wait(.5) do
  local hour=(15+(workspace:GetServerTimeNow()-epoch)/60)%24
  lighting.ClockTime=hour
  lighting.Brightness=.95+math.max(0,math.sin((hour-6)*math.pi/12))*1.4
 end
end)
