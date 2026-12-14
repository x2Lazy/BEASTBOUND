local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local DS=game:GetService("DataStoreService"):GetDataStore("Beastbound_v2")
local Path=game:GetService("PathfindingService")
local Debris=game:GetService("Debris")
local C=require(RS:WaitForChild("BeastboundShared"):WaitForChild("Config"))
local Rig=require(script.Parent.Rig)
local remote=Instance.new("RemoteEvent");remote.Name="BeastboundCommand";remote.Parent=RS
local world=Instance.new("Folder");world.Name="BeastboundRuntime";world.Parent=workspace
local rng=Random.new();local states={};local wild={};local spawn=workspace:FindFirstChildWhichIsA("SpawnLocation",true);local origin=spawn and spawn.Position or Vector3.zero
local scenery=Instance.new("Folder");scenery.Name="BeastboundScenery";scenery.Parent=workspace;require(script.Parent.World).build(origin,scenery)
local function ground(pos)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;local ignore={world};for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignore,p.Character) end end;params.FilterDescendantsInstances=ignore
 local hit=workspace:Raycast(pos+Vector3.new(0,40,0),Vector3.new(0,-120,0),params);return Vector3.new(pos.X,hit and hit.Position.Y or origin.Y,pos.Z)
end
local function gene(species)
 local a=rng:NextInteger(1,4);local b=(a+rng:NextInteger(1,3)-1)%4+1
 return {species=species,seed=rng:NextInteger(1,1000000000),element=C.Elements[a],secondary=C.Elements[b],trait=C.Traits[rng:NextInteger(1,4)],level=1,xp=0,points=0,nodes={},mastery=0}
end
local function stat(g,branch) local n=0;for i=1,10 do if g.nodes[branch..i] then n+=1 end end;return n end
local function maxhp(g) return C.Species[g.species].hp+(g.level-1)*12+stat(g,"Defense")*8+(g.trait=="Guardian" and 15 or 0)+stat(g,"Evolution")*5 end
local function make(g,pos)
 local r=Rig.new(g.species,C.Colors[g.element],g.seed);r.model.Parent=world;r.hp=maxhp(g);r.g=g;r.hit=0;r.energy=100;r.cd={};r.model:SetAttribute("Element",g.element);Rig.pose(r,ground(pos),0,false,false,0);return r
end
local function sync(p,s,msg)
 local g=s.data.creatures[s.data.active];local r=s.r;remote:FireClient(p,"State",{creatures=s.data.creatures,active=s.data.active,hp=r and math.floor(r.hp) or 0,maxhp=g and maxhp(g) or 0,energy=r and math.floor(r.energy) or 0,summoned=r~=nil,mode=s.mode,message=msg,cd=r and r.cd or {},saved=s.loaded,target=s.target and s.target.index,lockUntil=s.lockUntil or 0})
end
local function clear(s) if s.r then local r=s.r;s.runtime=s.runtime or {};s.runtime[r.g.seed]={hp=r.hp,energy=r.energy,cd=r.cd};s.lockUntil=workspace:GetServerTimeNow()+(r.hp<=0 and 30 or 10);r.model:Destroy();s.r=nil end;s.target=nil;s.mode="Follow" end
local session=game:GetService("HttpService"):GenerateGUID(false)
local function save(p,s,release)
 if not s.loaded or (s.releasing and not release) then return end
 if release then s.releasing=true end
 while s.saving do task.wait(.1) end;if not s.loaded or (s.releasing and not release) then return end;s.saving=true
 local ok,result=pcall(function() return DS:UpdateAsync("p"..p.UserId,function(old)
 if type(old)~="table" or old.session~=session then return nil end
 return {payload=s.data,session=release and "" or session,expires=release and 0 or os.time()+180}
 end) end);s.saving=false;if release and ok then s.loaded=false end
 if not ok then warn("Beastbound save: "..tostring(result)) elseif not result then s.loaded=false;p:Kick("Save session lost. Please rejoin.") end
end
local function setup(p)
 local s={data={creatures={},active=0},mode="Follow",last=0};states[p]=s
 local ok,data=pcall(function() return DS:UpdateAsync("p"..p.UserId,function(old)
 if type(old)=="table" and old.session and old.session~="" and old.session~=session and (old.expires or 0)>os.time() then return nil end
 local payload=type(old)=="table" and (old.payload or old) or s.data
 if type(payload.creatures)~="table" or (#payload.creatures>0 and not payload.creatures[payload.active]) then payload=s.data end
 return {payload=payload,session=session,expires=os.time()+180}
 end) end)
 if states[p]~=s then if ok and data then s.loaded=true;s.data=data.payload;save(p,s,true) end;return end
 if ok and not data then p:Kick("Your creatures are active in another server. Try again shortly.");return end
 if not ok and not Run:IsStudio() then p:Kick("Saving unavailable. Please try again.");return end
 s.loaded=ok;if ok then s.data=data.payload end;s.ready=true
 p.CharacterRemoving:Connect(function() clear(s) end);sync(p,s,ok and "Welcome to Beastbound" or "Studio test: saving unavailable")
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
Players.PlayerRemoving:Connect(function(p) local s=states[p];if s then clear(s);states[p]=nil;save(p,s,true) end end)
game:BindToClose(function() for p,s in pairs(states) do save(p,s,true) end end)
local function refreshPlate(r)
 local name=r.boss and "Ancient Titan" or "Wild "..r.g.species
 r.label.Text=string.format("%s  •  Lv. %d     %d / %d",name,r.g.level,math.ceil(r.hp),r.max)
 r.healthFill.Size=UDim2.fromScale(math.clamp(r.hp/r.max,0,1),1)
end
local function label(r)
 local gui=Instance.new("BillboardGui")
 gui.Name="WildHealth"
 gui.Size=UDim2.fromOffset(202,36)
 gui.StudsOffsetWorldSpace=Vector3.new(0,3.1*r.scale+.75,0)
 gui.MaxDistance=r.boss and 120 or 72
 gui.AlwaysOnTop=false
 gui.LightInfluence=0
 gui.Parent=r.root
 local text=Instance.new("TextLabel",gui)
 text.Size=UDim2.fromScale(1,1)
 text.BackgroundColor3=Color3.fromRGB(15,24,39)
 text.BackgroundTransparency=.12
 text.TextColor3=r.boss and Color3.fromRGB(255,209,119) or Color3.new(1,1,1)
 text.Font=Enum.Font.GothamBold
 text.TextSize=13
 text.TextYAlignment=Enum.TextYAlignment.Top
 Instance.new("UICorner",text)
 Instance.new("UIPadding",text).PaddingTop=UDim.new(0,4)
 local track=Instance.new("Frame",gui)
 track.Size=UDim2.new(1,-16,0,6)
 track.Position=UDim2.fromOffset(8,23)
 track.BackgroundColor3=Color3.fromRGB(61,42,56)
 track.BorderSizePixel=0
 local fill=Instance.new("Frame",track)
 fill.BorderSizePixel=0
 fill.BackgroundColor3=r.boss and Color3.fromRGB(245,166,62) or Color3.fromRGB(247,94,87)
 r.label=text
 r.healthFill=fill
 refreshPlate(r)
end
local function spawnWild(i)
 local species=({"Wolf","Fox","Bear"})[(i-1)%3+1];local angle=i*2.399;local radius=i<=8 and 55 or 150+((i*37)%490);local pos=origin+Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius);local g=gene(species);g.level=i<=8 and 1 or math.floor(i/3);local r=make(g,pos);r.home=r.position;r.index=i;r.model:SetAttribute("WildIndex",i);r.boss=i==8;if r.boss then r.hp*=4 end;r.max=r.hp;wild[i]=r;label(r)
end
for i=1,32 do spawnWild(i) end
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
 feedback(e.owner,e,(e.shieldUntil or 0)>now and "Guard" or "Taken",before-e.hp)
end
local function hurt(p,s,t,amount)
 if not t or t.hp<=0 then return end
 local now=workspace:GetServerTimeNow()
 s.r.combatUntil=now+12
 t.bondExpiry=0
 local before=t.hp
 t.hp=math.max(0,t.hp-amount*((t.exposeUntil or 0)>now and 1.25 or 1))
 t.enemy=s.r
 refreshPlate(t)
 feedback(p,t,t.hp<=0 and "Finish" or "Hit",before-t.hp)
 fx(t.position+Vector3.new(0,2,0),C.Colors[s.r.g.element],2)
 if t.hp<=0 then local g=s.r.g;g.xp+=t.boss and 100 or 30;while g.xp>=g.level*50 do g.xp-=g.level*50;g.level+=1;g.points+=2 end;t.model:Destroy();wild[t.index]=nil;s.target=nil;task.delay(12,function() spawnWild(t.index) end);sync(p,s,"Victory! Experience earned") end
end
local function cast(p,s,r,a,id,now)
 local t=s.target;local k=a.kind;local selfOnly=({shield=true,heal=true,cleanse=true,energy=true,haste=true,reflect=true,retreat=true})[k]
 if now<(r.busyUntil or 0) or r.energy<a.cost or now<(r.cd[id] or 0) or (not selfOnly and (not t or t.hp<=0 or (t.position-r.position).Magnitude>a.range)) then sync(p,s,"Power unavailable: check energy, range or cooldown");return end
 r.busyUntil=now+.8;r.model:SetAttribute("AttackAt",now);r.energy-=a.cost;r.cd[id]=now+a.cd;r.g.mastery+=1
 local d=a.damage
 task.delay(.32,function() if s.r~=r or r.hp<=0 or (not selfOnly and (not t or t.hp<=0 or (t.position-r.position).Magnitude>a.range+2)) then return end
 if k=="heal" then heal(p,r,d)
 elseif k=="shield" then r.shieldUntil=now+5
 elseif k=="reflect" then r.reflectUntil=now+5
 elseif k=="cleanse" then r.slowUntil=0;r.weakUntil=0;r.exposeUntil=0;r.dotUntil=0
 elseif k=="energy" then r.energy=math.min(100,r.energy+45)
 elseif k=="haste" then r.hasteUntil=now+5
 elseif k=="retreat" then s.target=nil;s.mode="Retreat";r.hasteUntil=now+5
 elseif k=="area" then for _,w in pairs(wild) do if (w.position-r.position).Magnitude<=a.range then hurt(p,s,w,d) end end
 else
 if k=="execute" and t.hp<t.max*.25 then d*=1.7 elseif k=="double" then d*=1.45 elseif k=="drain" then heal(p,r,d*.5) elseif k=="slow" then t.slowUntil=now+4 elseif k=="weaken" then t.weakUntil=now+5 elseif k=="expose" then t.exposeUntil=now+5 elseif k=="burn" or k=="bleed" then t.dotUntil=now+4;t.dotNext=now+1;t.dotOwner=p;t.dotDamage=d*.22 elseif k=="dash" then r.hasteUntil=now+3 elseif k=="hybrid" then local pair=r.g.element..r.g.secondary;if string.find(pair,"Fire") then t.dotUntil=now+4;t.dotNext=now+1;t.dotOwner=p;t.dotDamage=d*.25 end;if string.find(pair,"Ice") then t.slowUntil=now+5 end;if string.find(pair,"Lightning") then d*=1.3 end;if string.find(pair,"Nature") then heal(p,r,d*.4) end end
 hurt(p,s,t,d)
 end
 fx(r.position+Vector3.new(0,1,0),C.Colors[r.g.secondary],5)
 end)
end
remote.OnServerEvent:Connect(function(p,cmd,arg)
 local s=states[p];local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if not s or not s.ready or not root or not hum or hum.Health<=0 or type(cmd)~="string" then return end
 local now=workspace:GetServerTimeNow();if now-s.last<.15 then return end;s.last=now;local g=s.data.creatures[s.data.active];local r=s.r
 if cmd=="Sync" then sync(p,s);return
 elseif cmd=="Summon" then if not g then sync(p,s,"Tame a wild creature first!");return end;if now<(s.lockUntil or 0) or (r and now<(r.combatUntil or 0)) then sync(p,s,"Combat lockout active");return end;if r then clear(s) else s.r=make(g,root.Position+Vector3.new(4,0,0));s.r.owner=p;local old=s.runtime and s.runtime[g.seed];if old then s.r.hp=old.hp>0 and math.min(old.hp,maxhp(g)) or maxhp(g)*.35;s.r.energy=old.energy;s.r.cd=old.cd end;fx(s.r.position+Vector3.new(0,2,0),C.Colors[g.element],5) end
 elseif cmd=="Select" and type(arg)=="number" and arg%1==0 and s.data.creatures[arg] and not r and now>=(s.lockUntil or 0) then s.data.active=arg
 elseif cmd=="Skill" and type(arg)=="string" and C.Nodes[arg] and g and not r then local n=C.Nodes[arg];if g.points>0 and not g.nodes[arg] and (not n.requires or g.nodes[n.requires]) then g.nodes[arg]=true;g.points-=1 end
 elseif cmd=="Equip" and g and type(arg)=="table" and type(arg.slot)=="number" and arg.slot%1==0 and arg.slot>=1 and arg.slot<=4 and type(arg.id)=="string" and (C.Powers[arg.id] or (C.Nodes[arg.id] and g.nodes[arg.id])) and not r then
  g.slots=g.slots or {"Bolt","Burst","Mend","Rush"};g.slots[arg.slot]=arg.id
 elseif cmd=="Tame" then
  local t=nearest(root.Position,12);if not t or t.boss or #s.data.creatures>=12 or (r and t.hp>t.max*.3) or (not r and t.g.level>3) then sync(p,s,"Approach a beginner beast or weaken a stronger beast first");return end
  if t.bondOwner and t.bondOwner~=p and now<(t.bondExpiry or 0) then return end
  if s.bond and now<s.bond.expires then return end
  local difficulty=math.clamp(math.ceil(t.g.level/3)+(t.g.species=="Bear" and 1 or 0),1,5)
  t.bondOwner=p;t.bondExpiry=now+45;s.bond={t=t,trust=0,stress=0,difficulty=difficulty,expires=now+45,start=now+.7,center=rng:NextNumber(.25,.75)}
  remote:FireClient(p,"Bond",{start=s.bond.start,center=s.bond.center,width=.23/difficulty,trust=0,stress=0,difficulty=difficulty})
 elseif cmd=="BondHit" then
  local q=s.bond;if not q then return end;local t=q.t
  if now>q.expires or not t.model.Parent or t.hp<=0 or (root.Position-t.position).Magnitude>14 then s.bond=nil;remote:FireClient(p,"BondEnd","Bond interrupted");return end
  if now<q.start then return end
  local phase=((now-q.start)*(.65+q.difficulty*.16))%2;local marker=1-math.abs(phase-1)
  if math.abs(marker-q.center)<=.23/q.difficulty+.035 then q.trust+=1 else q.stress+=1 end
  if q.trust>=q.difficulty+2 then
   if #s.data.creatures>=12 then s.bond=nil;remote:FireClient(p,"BondEnd","Inventory full");return end
   t.g.points=2;t.g.slots={"Bolt","Burst","Mend","Rush"};table.insert(s.data.creatures,t.g);if s.data.active==0 then s.data.active=1 end;t.hp=0;t.model:Destroy();wild[t.index]=nil;s.target=nil;s.bond=nil;task.delay(12,function() spawnWild(t.index) end);remote:FireClient(p,"BondEnd","Creature bonded!");sync(p,s,"Creature bonded! Press T to summon");return
  elseif q.stress>=3 then s.bond=nil;t.bondExpiry=now+5;remote:FireClient(p,"BondEnd","The beast resisted");return end
  q.start=now+.65;q.center=rng:NextNumber(.25,.75);remote:FireClient(p,"Bond",{start=q.start,center=q.center,width=.23/q.difficulty,trust=q.trust,stress=q.stress,difficulty=q.difficulty})

 elseif r then
  if cmd=="Attack" then local chosen=type(arg)=="number" and wild[arg];s.target=chosen and chosen.hp>0 and (chosen.position-root.Position).Magnitude<65 and chosen or nearest(root.Position,65);s.mode="Attack"
  elseif cmd=="Follow" or cmd=="Defend" or cmd=="Retreat" then s.target=nil;s.mode=cmd
  elseif cmd=="Power" and type(arg)=="string" and table.find(g.slots or {"Bolt","Burst","Mend","Rush"},arg) and C.Nodes[arg] and g.nodes[arg] then cast(p,s,r,C.Nodes[arg],arg,now)
  elseif cmd=="Power" and type(arg)=="string" and table.find(g.slots or {"Bolt","Burst","Mend","Rush"},arg) and C.Powers[arg] then local a=table.clone(C.Powers[arg]);a.kind=arg=="Mend" and "heal" or arg=="Burst" and "area" or arg=="Rush" and "dash" or "strike";if arg=="Mend" then a.damage=35 end;cast(p,s,r,a,arg,now) end
 end;sync(p,s)
end)
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function blocked(r,delta)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;local ignore={world};for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignore,p.Character) end end;params.FilterDescendantsInstances=ignore;params.RespectCanCollide=true
 return workspace:Raycast(r.position+Vector3.new(0,1.5,0),delta,params)~=nil
end
local function move(r,goal,dt,attack)
 local delta=flat(goal-r.position);local now=workspace:GetServerTimeNow();local speed=C.Species[r.g.species].speed*((r.slowUntil or 0)>now and .5 or 1)*((r.hasteUntil or 0)>now and 1.5 or 1);local desired=delta.Magnitude>1.2 and delta.Unit*math.min(speed,delta.Magnitude*4) or Vector3.zero
 r.velocity=(r.velocity or Vector3.zero):Lerp(desired,1-math.exp(-10*dt));if delta.Magnitude<1.2 then r.velocity=Vector3.zero end;local step=r.velocity*dt;if step.Magnitude>delta.Magnitude then step=delta end;local pos=r.position;local yaw=r.yaw
 if step.Magnitude>.01 and not blocked(r,step.Unit*(step.Magnitude+1.1)) then local nextPos=ground(pos+step);if math.abs(nextPos.Y-pos.Y)<2 then pos=Vector3.new(nextPos.X,pos.Y+(nextPos.Y-pos.Y)*(1-math.exp(-15*dt)),nextPos.Z) end end
 if attack and r.face then local f=flat(r.face-pos);if f.Magnitude>.1 then desired=f end end
 if desired.Magnitude>.1 then local target=math.atan2(-desired.X,-desired.Z);local diff=math.atan2(math.sin(target-yaw),math.cos(target-yaw));yaw+=diff*(1-math.exp(-12*dt)) end
 Rig.pose(r,pos,yaw,flat(pos-r.position).Magnitude>.01,attack,dt)
end
local function route(r,goal)
 local delta=flat(goal-r.position);if delta.Magnitude<1 then return goal end
 if not blocked(r,delta) then r.waypoints=nil;r.pathGoal=nil;return goal end
 if not r.pathBusy and os.clock()-(r.pathTime or 0)>1 and (not r.pathGoal or flat(goal-r.pathGoal).Magnitude>5 or not r.waypoints) then
 r.pathBusy=true;r.pathTime=os.clock();r.pathGoal=goal;local start=r.position;task.spawn(function() local path=Path:CreatePath({AgentRadius=2,AgentHeight=4,AgentCanJump=false});local ok=pcall(function() path:ComputeAsync(start+Vector3.new(0,2,0),goal+Vector3.new(0,2,0)) end);if r.model.Parent and r.pathGoal==goal and ok and path.Status==Enum.PathStatus.Success then r.waypoints=path:GetWaypoints();r.wp=2 end;r.pathBusy=false end)
 end
 local w=r.waypoints and r.waypoints[r.wp];while w and flat(w.Position-r.position).Magnitude<1.8 do r.wp+=1;w=r.waypoints[r.wp] end;if w then return w.Position end;r.waypoints=nil;return r.position
end
local elapsed=0;local ticktime=0
Run.Heartbeat:Connect(function(dt) elapsed+=dt;ticktime+=dt;if elapsed<.033 then return end;dt=math.min(elapsed,.2);elapsed=0;local now=workspace:GetServerTimeNow()
 for p,s in pairs(states) do local r=s.r;local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");if r and root then r.energy=math.min(100,r.energy+8*dt);if r.g.trait=="Regenerator" then r.hp=math.min(maxhp(r.g),r.hp+dt) end;local t=s.target;if s.mode=="Defend" and (not t or t.hp<=0) then for _,w in pairs(wild) do if w.enemy==r then s.target=w;break end end;t=s.target end
 if t and t.hp>0 and (t.position-root.Position).Magnitude<80 then local d=(t.position-r.position).Magnitude;if d>4 then move(r,route(r,t.position),dt,false) else r.face=t.position;move(r,r.position,dt,true);if now-r.hit>1.2 and now>=(r.busyUntil or 0) then r.hit=now;r.model:SetAttribute("AttackAt",now);r.busyUntil=now+.65;task.delay(.3,function() if s.r==r and r.hp>0 and t.hp>0 and (t.position-r.position).Magnitude<6 then hurt(p,s,t,C.Species[r.g.species].damage+stat(r.g,"Offense")*2) end end) end end else s.target=nil;local goal=r.followGoal;if not goal or (root.Position-(r.followAnchor or root.Position)).Magnitude>5 then r.followAnchor=root.Position;goal=root.Position-root.CFrame.LookVector*5+root.CFrame.RightVector*3;r.followGoal=goal end;if (goal-r.position).Magnitude>90 then r.velocity=Vector3.zero;r.waypoints=nil;Rig.pose(r,ground(goal),r.yaw,false,false,dt) else move(r,route(r,goal),dt,false) end end
 if r.hp<=0 then clear(s);sync(p,s,"Creature defeated; summon again") elseif ticktime>=.5 then sync(p,s) end end end
 for _,w in pairs(wild) do if (w.dotUntil or 0)>now and now>=(w.dotNext or 0) then w.dotNext=now+1;local owner=states[w.dotOwner];if owner and owner.r then hurt(w.dotOwner,owner,w,w.dotDamage) end end;if w.hp<=0 then continue end;if w.bondOwner and now<(w.bondExpiry or 0) then continue end;local e=w.enemy;if not e and not (w.bondOwner and now<(w.bondExpiry or 0)) then for _,st in pairs(states) do if st.r and st.r.hp>0 and (st.r.position-w.position).Magnitude<12 and (w.g.species=="Bear" or w.g.level>3) then e=st.r;w.enemy=e;break end end end;if e and e.model.Parent and e.hp>0 and (e.position-w.home).Magnitude<35 then if (e.position-w.position).Magnitude>4 then move(w,route(w,e.position),dt,false) else w.face=e.position;move(w,w.position,dt,true);if now-w.hit>1.5 then w.hit=now;w.model:SetAttribute("AttackAt",now);e.combatUntil=now+12;local damage=math.max(3,(w.boss and 22 or 9)-stat(e.g,"Defense"))*((w.weakUntil or 0)>now and .6 or 1)*((e.shieldUntil or 0)>now and .4 or 1);receiveHit(e,damage,now);if (e.reflectUntil or 0)>now then for p,s in pairs(states) do if s.r==e then hurt(p,s,w,damage*.6);break end end end end end else w.enemy=nil;if not w.wanderGoal or now>=(w.wanderUntil or 0) then w.wanderGoal=w.home+Vector3.new(rng:NextNumber(-9,9),0,rng:NextNumber(-9,9));w.wanderUntil=now+rng:NextNumber(7,13) end;move(w,route(w,w.wanderGoal),dt,false) end end
 if ticktime>=.5 then for p,s in pairs(states) do if s.ready and not s.r then sync(p,s) end end;ticktime=0 end
end)
task.spawn(function() while task.wait(90) do for p,s in pairs(states) do task.spawn(save,p,s) end end end)
