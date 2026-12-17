local Instinct=require(game.ReplicatedStorage.BeastboundShared.Instinct)
local WildMotion=require(script.Parent.WildMotion)
local Radiance=require(script.Parent.Radiance)
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local world=workspace:WaitForChild("BeastboundRuntime")
local choreograph=require(script.Parent.Choreography)
local Resonance=require(script.Parent.Resonance)
local performancePose=require(script.Parent.PerformancePose)
local Astral=require(script.Parent.Astral)
local Veil=require(script.Parent.Veil)
local colors=require(RS.BeastboundShared.Config).Colors
local rigs={}
local light=game.Players.LocalPlayer:GetAttribute("ReducedFX")==true
local Carving=require(RS:WaitForChild("BeastboundShared"):WaitForChild("Carving"))
local detailFolder=Instance.new("Folder",workspace)
detailFolder.Name="LocalWildlife"
-- Compile each motion group once, keeping matching arrays of parts and rest poses.
local function indexRig(parts)
 local groups={}
 for part,v in parts do
  local key=v.group or "body"
  local group=groups[key]
  if not group then group={parts={},rest={}};groups[key]=group end
  if key=="head" or key=="jaw" then
   local nose=v.cf.Position.Z-part.Size.Z*.5
   if not group.front or nose<group.front then
    group.front=nose
    group.socket=Vector3.new(0,v.cf.Position.Y,nose)
   end
  end
  table.insert(group.parts,part);table.insert(group.rest,v.cf)
 end
 return groups
end
local function drop(r)
 if not r.detail then return end
 r.detail:Destroy();r.detail=nil;r.full=nil;r.fullGroups=nil;r.elapsed=.25;r.lastFar=nil
 for p in pairs(r.parts) do if p.Parent then p.LocalTransparencyModifier=0 end end
end
-- Rank in batches and admit one new assembly per frame to bound creation work.
local function rank(camera)
 local full=game.Players.LocalPlayer:GetAttribute("FullWildlife")
 local radius=full and (light and 135 or 245) or light and 24 or 48
 local eye=camera.CFrame.Position
 local candidates={}
 for m,r in pairs(rigs) do
  r.want=false
  if not m.Parent or m:GetAttribute("Ranger") then continue end
  local d=(r.root.Position-eye).Magnitude
  if full then
   r.want=d<radius+(r.detail and 9 or 0)
  elseif d<radius+(r.detail and 9 or 0) then
   local _,visible=camera:WorldToViewportPoint(r.root.Position)
   r.score=d-(r.detail and 6 or 0)+(visible and 0 or 22)
   table.insert(candidates,r)
  end
 end
 if not full then
  table.sort(candidates,function(a,b) return a.score<b.score end)
  for i=1,math.min(light and 2 or 6,#candidates) do candidates[i].want=true end
 end
 for _,r in pairs(rigs) do if not r.want then drop(r) end end
end
local nearby={}
local lastEye
local player=game.Players.LocalPlayer
local originalShadows=game.Lighting.GlobalShadows
player:GetAttributeChangedSignal("ReducedFX"):Connect(function()
 light=player:GetAttribute("ReducedFX")==true
 game.Lighting.GlobalShadows=not light and originalShadows
end)
local function register(m)
 if rigs[m] or not m:IsA("Model") or not m:GetAttribute("CreatureRig") then return end
 local root=m:WaitForChild("Root",5);if not root or not m.Parent or rigs[m] then return end
 local r={style=Instinct[m.Name],form=m:GetAttribute("Form"),root=root,cf=root.CFrame,parts={},phase=0,speed=0,scale=m:GetAttribute("Scale") or 1};rigs[m]=r;nearby[m]=r
 local function add(p) if p:IsA("BasePart") and p:GetAttribute("Rest") then if r.full or r.hidden then p.LocalTransparencyModifier=1 end;r.proxyGroups=nil;r.parts[p]={cf=p:GetAttribute("Rest"),group=p:GetAttribute("Group")} end end
 for _,p in ipairs(m:GetChildren()) do add(p) end
 r.add=m.ChildAdded:Connect(add)
 r.remove=m.ChildRemoved:Connect(function(p)
  if r.parts[p] then r.parts[p]=nil;r.proxyGroups=nil end
 end)
end
world.ChildRemoved:Connect(function(m)
 local r=rigs[m]
 if not r then return end
 r.add:Disconnect();r.remove:Disconnect()
 drop(r);rigs[m]=nil;nearby[m]=nil
end)
world.ChildAdded:Connect(function(m) task.spawn(register,m) end);for _,m in ipairs(world:GetChildren()) do task.spawn(register,m) end
-- Keep plate ownership on the server. Cull overlapping labels only on this client.
local selected
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,s)
 if kind=="State" then selected=s.target end
end)
local function plates(camera)
 local visible={}
 for m,r in pairs(rigs) do
  local id=m:GetAttribute("WildIndex")
  local plate=id and r.root:FindFirstChild("WildHealth")
  if not plate then continue end
  local delta=(r.root.Position-camera.CFrame.Position).Magnitude
  if delta>plate.MaxDistance+10 then continue end
  local point,onScreen=camera:WorldToViewportPoint(r.root.Position+plate.StudsOffsetWorldSpace)
  if not onScreen then plate.Enabled=false;continue end
  local priority=id==selected and -100 or m:GetAttribute("Activity")=="Fighting" and -40 or 0
  table.insert(visible,{gui=plate,x=point.X,y=point.Y,score=priority+delta})
 end
 table.sort(visible,function(a,b) return a.score<b.score end)
 local used={}
 for _,a in ipairs(visible) do
  local clear=#used<4
  for _,b in ipairs(used) do
   if math.abs(a.x-b.x)<226 and math.abs(a.y-b.y)<55 then clear=false;break end
  end
  a.gui.Enabled=clear
  if clear then table.insert(used,a) end
 end
end
local nextPlate=0
local bodies,transforms={},{}
Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera
 if not camera then return end
 table.clear(bodies);table.clear(transforms)
 local now=workspace:GetServerTimeNow()
 if now>=nextPlate or not lastEye or (lastEye-camera.CFrame.Position).Magnitude>20 then
  nextPlate=now+.14;lastEye=camera.CFrame.Position
  plates(camera);rank(camera)
  table.clear(nearby)
  for m,r in pairs(rigs) do
   if not r.hidden or (r.root.Position-lastEye).Magnitude<250 then nearby[m]=r end
  end
 end
 local installed=false
 local eye=camera.CFrame.Position
 local screen=camera.ViewportSize
 dt=math.min(dt,.1)
 for m,r in pairs(nearby) do
  if not m.Parent then drop(r);rigs[m]=nil;nearby[m]=nil;continue end
  local distance=(r.root.Position-eye).Magnitude
  if distance>(light and 135 or 245) then
   drop(r);r.want=false
   if not r.hidden then
    r.hidden=true
    for p in pairs(r.parts) do if p.Parent then p.LocalTransparencyModifier=1 end end
   end
   continue
  elseif r.hidden then
   r.hidden=false;r.elapsed=.25;r.lastFar=nil
   for p in pairs(r.parts) do if p.Parent then p.LocalTransparencyModifier=0 end end
  end
  local target=r.root.CFrame;local old=r.cf.Position
  if distance>28 and not m:GetAttribute("RiseAt") then
   local pixel=camera:WorldToViewportPoint(target.Position)
   local size=screen
   if pixel.Z<0 or pixel.X< -100 or pixel.Y< -100 or pixel.X>size.X+100 or pixel.Y>size.Y+100 then
    r.elapsed=.25;continue
   end
  end
  if r.full and r.charm~=m:GetAttribute("Charm") then drop(r) end
  if not installed and r.want and not r.full then
   r.charm=m:GetAttribute("Charm")
   r.detail,r.full=Carving.build(m.Name,r.scale,m:GetAttribute("CoatOverride"),m:GetAttribute("Stage"),m:GetAttribute("Path"),r.charm,m:GetAttribute("CoatSeed"))
   if r.full then
    for p in pairs(r.parts) do if p.Parent then p.LocalTransparencyModifier=1 end end
    r.fullGroups=indexRig(r.full)
    r.detail.Parent=detailFolder;r.elapsed=.25;installed=true
   end
  end
  r.elapsed=(r.elapsed or 0)+dt
  local recall=m:GetAttribute("RecallAt")
  local stamp=m:GetAttribute("AttackAt")
  local riseAt=m:GetAttribute("RiseAt")
  local busy=recall or now-(stamp or -20)<2 or now-(riseAt or -20)<3.4
  if not busy and r.elapsed<(distance>185 and .083 or distance>105 and .044 or distance>78 and .028 or 0) then continue end
  local arrival=riseAt and now-riseAt or 10
  local flying=r.style and r.style.medium=="Sky" and m:GetAttribute("Activity")~="Sleeping"
  if not busy and not flying and not r.full and distance>180 then
   -- A rigid silhouette at range avoids per-joint work and shadow invalidations.
   if r.lastFar~=target then
    local base=target*CFrame.new(0,-1.7*r.scale,0)
    for p,v in pairs(r.parts) do
     if p.Parent then table.insert(bodies,p);table.insert(transforms,base*v.cf) end
    end
    r.lastFar=target
   end
   r.cf=target;r.filtered=target;r.elapsed=0;continue
  end
  r.lastFar=nil
  local dt=math.min(r.elapsed,.25);r.elapsed=0
  if (target.Position-old).Magnitude>35 then r.cf=target;r.filtered=target else
   local follow=1-math.exp(-dt*(busy and 24 or 19))
   r.filtered=(r.filtered or r.cf):Lerp(target,follow)
   r.cf=r.cf:Lerp(r.filtered,follow)
  end
  local d=r.cf.Position-old;local speed=Vector3.new(d.X,0,d.Z).Magnitude/math.max(dt,.001);r.speed+=(math.min(speed,30)-r.speed)*(1-math.exp(-9*dt));local gait=math.clamp(r.speed/7,0,1);r.phase+=dt*r.speed*(m.Name=="Bear" and 1.24 or m.Name=="Fox" and 1.89 or 1.55)
  local sc=r.scale;local base=r.cf*CFrame.new(0,-1.7*sc,0);local age=now-(stamp or -100);local strike,shift=0,0
  local elapsed=now-(m:GetAttribute("ReactAt") or -10)
  local reaction=m:GetAttribute("Reaction")
  local color=colors[m:GetAttribute("Element")] or Color3.fromHex("B3C7FF")
  if m:GetAttribute("LeadSeal") and distance<80 and (arrival>=0 and arrival<.6 and not r.gate or recall and not r.farewell) then
   r.gate=true;r.farewell=recall
   local offset=workspace.CurrentCamera.CFrame.LookVector
   local radius=math.clamp(13.8*sc,11,25)
   Astral.portal(base.Position+Vector3.yAxis*radius*.41+offset*radius*.19,radius,recall and .93 or 1.94,recall,color)
  end
  if arrival<1.6 then
   if not r.seal and arrival>=0 then r.seal=Veil.open(base.Position,sc,color,m:GetAttribute("Element"),m:GetAttribute("Exalted")) end
   local t=math.clamp((arrival-.21)/1.08,0,1)
   local ease=t*t*(3-2*t)
   base*=CFrame.new(0,(-8*(1-ease)+.19*math.sin(math.pi*t))*sc,0)*CFrame.Angles(.23*(1-ease),-.72*(1-ease),0)
   gait=0
  end
  if r.seal then r.seal(arrival);if arrival>=1.6 then r.seal=nil end end
  if r.style then
   if arrival<r.style.duration then base*=WildMotion.enter(r.style,arrival,sc);gait=0 end
   if recall then
    local u=math.clamp((now-recall)/.9,0,1)
    if not r.recalled then
     r.recalled=true;Radiance.wave(base.Position,color,3.5*sc,.68,false)
    end
    local fade=u*u*(3-2*u)
    local arc=math.sin(math.pi*u)
    base*=CFrame.new(0,(arc*.67-9*fade)*sc,arc*.44)*CFrame.Angles(-.42*arc,fade*r.style.side*2.6,0)
    gait=0
   end
  end
  local form=r.form
  local beat,amp=0,0
  if flying then
   local freq=form=="insect" and 5.8 or form=="bird" and 2.55 or 1.12
   beat=now*freq*6.283+sc*8
   local glide=form=="insect" and 0 or m:GetAttribute("Activity")=="Gliding" and .88 or math.clamp((math.sin(now*.97+sc*13)-.24)*2,0,1)
   amp=(1-glide*.94)*(form=="insect" and .57 or .91)
   local bank=math.clamp(r.cf:VectorToObjectSpace(target.LookVector).X*2.9,-.48,.48)
   local lift=m:GetAttribute("Role")=="Sky" and 0 or 1.1
   base*=CFrame.new(0,(lift+.19*math.sin(beat)*amp)*sc,0)*CFrame.Angles(-.14+.068*math.sin(beat)*amp,0,bank)
   gait=0
  end
  if form=="rabbit" and not r.full then
   local hop=math.max(0,math.sin(r.phase)) * gait
   base*=CFrame.new(0,hop*.72*sc,0)*CFrame.Angles(.19*math.cos(r.phase)*gait,0,0)
  elseif form=="bird" or form=="insect" or form=="dragon" then
   local hover=form=="insect" and .55 or 0
   base*=CFrame.new(0,(hover+gait*.83+math.sin(now*5)*(.13*gait+hover*.2))*sc,0)
  elseif form=="lizard" or form=="turtle" then
   base*=CFrame.Angles(0,math.sin(r.phase)*gait*.14,0)
  end
  if elapsed>=0 and elapsed<2 then
   if reaction=="Dodge" then
    gait*=1-math.sin(math.pi*math.clamp(elapsed/.52,0,1))
   elseif reaction=="Guard" or reaction=="Counter" then
    local t=math.clamp(elapsed/(reaction=="Guard" and 1.85 or .59),0,1)
    local brace=math.sin(t*math.pi)^.44
    base*=CFrame.new(0,-.29*brace*sc,.25*brace)*CFrame.Angles(-.12*brace,0,0)
   elseif reaction=="Ultimate" then
    local t=math.min(elapsed/.95,1)
    base*=CFrame.new(0,math.sin(t*math.pi)*1.2*sc,0)*CFrame.Angles(.27*math.sin(t*math.pi*2),0,0)
   end
  end
  local wind=m:GetAttribute("Windup") or .31
  local action=m:GetAttribute("MoveName")
  local motion=performancePose(r,m,age,wind,action,elapsed,reaction,arrival,m:GetAttribute("Aim"))
  local twist,rise=0,0
  if motion then
   base*=motion.root
   shift=motion.slide
   strike=motion.jaw
   if not flying then gait*=1-math.clamp(motion.tuck,0,1) end
  end
  Veil.motion(r,m,age,wind,action,elapsed,reaction,color)
  local breath=math.sin(os.clock()*(m.Name=="Bear" and 1.6 or 2.4)+sc)
  local bob=(math.sin(r.phase*2)*.066*gait+breath*.038*(1-gait)+rise)*sc
  local recoil=math.clamp(1-(now-(m:GetAttribute("HitAt") or -10))/.24,0,1)
  local activity=m:GetAttribute("Activity")
  if r.style then
   base*=WildMotion.life(r,activity,now,dt,gait<.1 and not busy)
   if r.style.medium=="Water" then
    local wave=now*r.style.pace*3.4
    base*=CFrame.new(0,sc*(.39+.22*math.sin(wave)),0)*CFrame.Angles(.12*math.cos(wave),.19*math.sin(wave),.1*math.sin(wave+.4))
    gait=0
   end
  end
  local down=activity=="Sleeping" and .8 or (activity=="Drinking" or activity=="Foraging" or activity=="Feeding") and .52 or 0
  r.down=(r.down or 0)+(down-(r.down or 0))*math.min(dt*5,1)
  local pose=r.style and choreograph(r,m,activity,age,wind,action,now,dt)
  if pose then
   base*=CFrame.new(0,pose[1]*sc,0)*CFrame.Angles(0,0,pose[3]*.35)
  elseif activity=="Sleeping" then base*=CFrame.new(0,-.62*sc,0)*CFrame.Angles(0,0,.14) end
  local land=math.sin(math.pi*math.clamp((arrival-1.23)/.34,0,1))
  bob-=land*.31*sc
  local chest=CFrame.new(0,bob,recoil*.24*sc)*CFrame.Angles(rise*.3,twist,.035*math.cos(r.phase)*gait)
  if not r.fullGroups and not r.proxyGroups then r.proxyGroups=indexRig(r.parts) end
  local groups=r.fullGroups or r.proxyGroups
  local jaw=groups.jaw or groups.head
  r.socket=nil
  for g,group in groups do
   local off=chest
   if g=="head" or g=="eyes" or g=="ears" or g=="jaw" then local pivot=Vector3.new(0,2.6,-1.3)*sc;off*=CFrame.new(pivot)*CFrame.Angles((motion and motion.neck or pose and -pose[2] or -r.down-strike*.48)+math.sin(r.phase)*.06*gait+breath*.03,.11*math.sin(os.clock()*1.3)*(1-gait),recoil*.13)*CFrame.new(-pivot)
    if g=="jaw" then
     local hinge=CFrame.new(0,2.45*sc,-2*sc)
     off*=hinge*CFrame.Angles(-(motion and motion.jaw or pose and pose[4] or 0),0,0)*hinge:Inverse()
    elseif g=="eyes" then
     local blink=activity=="Sleeping" or (now+sc*4)%4.4<.13
     if blink then off*=CFrame.new(0,0,.49*sc) end
    elseif g=="ears" then
     local ear=CFrame.new(0,3.3*sc,-1.7*sc)
     off*=ear*CFrame.Angles(.19*math.sin(now*12)*math.max(0,math.cos(now*2))^6,0,0)*ear:Inverse()
    end
   elseif g and g:sub(1,4)=="coil" then
    local j=tonumber(g:sub(5))
    local drag=motion and motion.sway*math.sin(j*.39)*math.min(j,5)*.43 or 0
    off*=CFrame.new((math.sin(now*3-j*.52)*.115*j+drag)*sc,math.sin(now*2-j*.28)*sc*.09,0)*CFrame.Angles(0,drag*.14,0)
   elseif g=="tail" then local pivot=Vector3.new(0,2,1.8)*sc;off*=CFrame.new(pivot)*CFrame.Angles(0,math.sin(now*(r.style and r.style.medium=="Water" and 5 or 2)+r.phase*.3)*(r.style and r.style.medium=="Water" and .62 or m.Name=="Fox" and .42 or .2)+(motion and motion.sway or 0),0)*CFrame.new(-pivot)
   elseif g and g:sub(1,4)=="wing" then
    local side=tonumber(g:sub(5))
    local pivot=CFrame.new(.78*side*sc,2.48*sc,0)
    local flap=flying and (.09+amp*math.cos(beat)) or breath*.12+math.sin(os.clock()*10)*gait*.52
    off*=pivot*CFrame.Angles(0,flying and side*.18*math.sin(beat)*amp or 0,side*(flap+(motion and motion.wing or 0)))*pivot:Inverse()
   elseif g and g:sub(1,3)=="arm" then
    local side=tonumber(g:sub(4))
    local mood=m:GetAttribute("Mood")
    local pivot=CFrame.new(1.21*side,3.41,0)
    local angle=-side*math.sin(r.phase)*gait*.73
    if mood=="Offering food" then angle=1.24+breath*.08 end
    local wave=mood=="Waving" and side==1 and 2.4+math.sin(os.clock()*10)*.4 or 0
    off*=pivot*CFrame.Angles(angle,0,wave)*pivot:Inverse()
   elseif g and g~="body" then
    local x,z=string.match(g,"([^:]+):([^:]+)")
    x=tonumber(x)
    z=tonumber(z)
    if x and z then
     local pivot=Vector3.new(x*.72,1.8,z)*sc
     local phase=r.phase+(x*z>0 and math.pi or 0)
     if form=="rabbit" then phase=r.phase+(z>0 and math.pi or 0)
     elseif r.speed>10 and not m:GetAttribute("Ranger") then phase=r.phase+(z>0 and math.pi or 0)+x*.47 end
     local swing=pose and pose[5]*(x*z>0 and -1 or 1) or math.sin(phase)*.56*gait
     if flying then swing=-1.04+.09*math.sin(beat-.7)*amp end
     if motion and not flying then
      swing=math.sin(phase)*.4*gait+motion.tuck*(z<0 and -.89 or .46)
     end
     local lift=(math.max(0,math.cos(phase))*.29*gait+(z<0 and math.max(0,rise)*1.2 or 0))*sc
     -- Counter the body's forward travel around the hip, keeping grounded paws fixed.
     if motion then lift+=math.max(0,motion.tuck)*sc*(z<0 and .55 or .22) end
     local brace=(flying or motion and motion.air) and 0 or -math.asin(math.clamp(shift/1.62,-1,1))
     local drop=1.62*(1-math.cos(brace))*sc
     off=CFrame.new(0,lift-drop,0)*CFrame.new(pivot)*CFrame.Angles(swing+brace,0,0)*CFrame.new(-pivot)
    end
   end
   local cf=base*off
   if group==jaw and group.socket then r.socket=cf*group.socket end
   local n=#bodies
   local rest=group.rest
   for i,p in ipairs(group.parts) do
    bodies[n+i]=p;transforms[n+i]=cf*rest[i]
   end
  end
  Resonance.cast(r,m,age,wind,action,color)
 end
 if #bodies>0 then workspace:BulkMoveTo(bodies,transforms,Enum.BulkMoveMode.FireCFrameChanged) end
end)
local bursts=require(script.Parent.EffectService)
local free,labels={},{}
local effects=Instance.new("Folder")
effects.Name="LocalCombatEffects"
effects.Parent=workspace
local function piece(size,cf,color,shape)
 local p=table.remove(free) or Instance.new("Part")
 p.Transparency=0
 p.Name="Impact"
 p.Shape=shape or Enum.PartType.Block
 p.Size=size
 p.CFrame=cf
 p.Color=color
 p.Material=Enum.Material.Neon
 p.Anchored=true
 p.CanCollide=false
 p.CanQuery=false
 p.CanTouch=false
 p.CastShadow=false
 p.Parent=effects
 return p
end
local function fade(part,duration,goal,delayTime)
 goal.Transparency=1
 Tween:Create(part,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,delayTime or 0),goal):Play()
 task.delay(duration+(delayTime or 0)+.08,function()
  if #free>=128 then part:Destroy();return end
  part.Parent=nil;table.insert(free,part)
 end)
end
local function arc(a,b,color)
 local previous=a
 for i=1,5 do
  local nextPoint=a:Lerp(b,i/5)
  if i<5 then nextPoint+=Vector3.new(math.sin(i*4),math.cos(i*3),math.sin(i*2))*.38 end
  local length=(nextPoint-previous).Magnitude
  if length>.01 then
   local line=piece(Vector3.new(.1,.1,length),CFrame.lookAt((previous+nextPoint)*.5,nextPoint),color)
   fade(line,.16,{Size=Vector3.new(.02,.02,length)})
  end
  previous=nextPoint
 end
end
local function flare(pos,color,radius,element)
 if light or #effects:GetChildren()>78 then return end
 local count=element=="Lightning" and 11 or 8
 local angle=math.random()*math.pi
 for i=1,count do
  local a=i*math.pi*2/count+angle
  local dir=Vector3.new(math.cos(a),element=="Fire" and 1.3 or i%3*.24,math.sin(a)).Unit
  local frame=CFrame.lookAt(pos+dir*.6,pos+dir)
  local streak=piece(Vector3.new(.13,.12,.52),frame,i%3==0 and Color3.new(1,1,1) or color)
  fade(streak,.29,{CFrame=frame+dir*radius,Size=Vector3.new(.03,.03,radius*.85)})
 end
 for j=1,2 do
  local c=CFrame.new(pos)*CFrame.Angles(.4*j,angle,math.pi/2)
  local disc=piece(Vector3.new(.055,.3,.3),c,color,Enum.PartType.Cylinder)
  disc.Transparency=.67
  fade(disc,.32,{Size=Vector3.new(.02,radius*(1+j*.38),radius*(1+j*.38))},j*.045)
 end
end
local function effect(data)
 local pos,color,radius=data.position,data.color,data.size
 local element=data.element
 if element then flare(pos,color,math.clamp(radius,2,7),element) end
 if not light then
  local span=math.clamp(radius,2.4,9)
  Veil.cut(CFrame.new(pos)*CFrame.Angles(.12,math.random()*6.28,.18),color,span,.28)
  if radius>=5 then Veil.cut(CFrame.new(pos)*CFrame.Angles(-.28,3.14,-.2),color,span*1.2,.39) end
 end
 local core=piece(Vector3.one*.45,CFrame.new(pos),color,Enum.PartType.Ball)
 core.Transparency=.32
 fade(core,.2,{Size=Vector3.one*math.min(radius,2.3)})
 if element=="Lightning" then
  for i=1,3 do
   local angle=i*math.pi*2/3
   arc(pos,pos+Vector3.new(math.sin(angle),.45,math.cos(angle))*radius,color)
  end
  return
 end
 for i=1,9 do
  local angle=i*math.pi*2/9
  local out=Vector3.new(math.cos(angle),0,math.sin(angle))
  local length=radius*(.48+.16*(i%4))
  if element=="Fire" then
   local ember=piece(Vector3.one*(.2+i%3*.11),CFrame.new(pos+out*.38),
    i%2==0 and Color3.fromRGB(255,198,69) or color,Enum.PartType.Ball)
   fade(ember,.32+.04*(i%4),{Position=pos+out*length+Vector3.yAxis*(1+i%3),Size=Vector3.one*.06})
  elseif element=="Ice" then
   local cf=CFrame.lookAt(pos+out*.4,pos+out)*CFrame.Angles(.72,0,0)
   local shard=piece(Vector3.new(.24,.24,.35),cf,color)
   Tween:Create(shard,TweenInfo.new(.11),{CFrame=cf*CFrame.new(0,0,-length*.5),Size=Vector3.new(.3,.3,length)}):Play()
   fade(shard,.27,{Size=Vector3.one*.04,Position=pos+out*length+Vector3.yAxis},.12)
  else
   local leaf=piece(Vector3.new(.29,.07,.58),CFrame.new(pos+out*.45),i%2==0 and Color3.fromRGB(191,253,105) or color)
   local endPoint=pos+out*length+Vector3.yAxis*(.55+i%3*.55)
   fade(leaf,.55,{CFrame=CFrame.new(endPoint)*CFrame.Angles(angle,angle*2,.8),Size=Vector3.new(.15,.04,.32)})
  end
 end
end
local palette={
 Hit=Color3.fromRGB(255,237,181),Taken=Color3.fromRGB(255,112,108),
 Heal=Color3.fromRGB(110,255,178),Guard=Color3.fromRGB(143,213,255),
 Finish=Color3.fromRGB(255,194,65)
}
local lane=0
local function number(data)
 lane=(lane+1)%3
 local cam=workspace.CurrentCamera
 if not cam or (cam.CFrame.Position-data.position).Magnitude>145 then return end
 local anchor=table.remove(labels) or piece(Vector3.one*.1,CFrame.new(data.position),Color3.new())
 anchor.Position=data.position;anchor.Parent=effects
 anchor.Transparency=1
 local gui=anchor:FindFirstChild("CombatNumber") or Instance.new("BillboardGui")
 gui.Name="CombatNumber"
 gui.Size=UDim2.fromOffset(156,44)
 gui.AlwaysOnTop=true
 gui.StudsOffset=Vector3.new((lane-1)*1.3,0,0)
 gui.Parent=anchor
 local text=gui:FindFirstChildOfClass("TextLabel") or Instance.new("TextLabel")
 text.TextTransparency=0
 text.BackgroundTransparency=1
 text.Size=UDim2.fromScale(1,1)
 text.Font=Enum.Font.GothamBold
 text.TextSize=data.kind=="Finish" and 32 or 21
 text.TextColor3=palette[data.kind]
 text.TextStrokeColor3=Color3.fromHex("09282F");text.TextStrokeTransparency=.08
 local prefix=({Heal="+",Guard="Guard  −",Taken="−",Finish="KO  "})[data.kind] or ""
 local amount=math.round(data.amount*10)/10
 text.Text=prefix..(amount==0 and "<0.1" or tostring(amount))
 text.Parent=gui
 Tween:Create(gui,TweenInfo.new(.78,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
  {StudsOffset=gui.StudsOffset+Vector3.new((lane-1)*.45,2.3,0)}):Play()
 Tween:Create(text,TweenInfo.new(.33,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,0,false,.42),
  {TextTransparency=1,TextStrokeTransparency=1}):Play()
 task.delay(.86,function()
  if #labels>=24 then anchor:Destroy();return end
  anchor.Parent=nil;table.insert(labels,anchor)
 end)
end
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,data)
 if kind=="BondEnd" or kind=="Step" then
  local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  if root then
   local won=data=="Creature bonded!"
   Veil.cut(root.CFrame*CFrame.Angles(0,0,.24),kind=="Step" and Color3.fromHex("74E9CD") or won and Color3.fromHex("FFD071") or Color3.fromHex("FA8D92"),won and 7 or 3,.41)
   bursts.emit(kind=="Step" and "Progress" or data=="Creature bonded!" and "Bond" or "Break",root.Position) end
 elseif kind=="Surge" then
  if not data.source or not data.aim or not data.source.Parent or not data.aim.Parent then return end
  local origin=data.source.Position
  if (workspace.CurrentCamera.CFrame.Position-origin).Magnitude>145 then return end
  Resonance.surge(data,rigs[data.source.Parent])
 elseif kind=="CombatNumber" then number(data)
 elseif kind=="Effect" then
  local camera=workspace.CurrentCamera
  if camera and (camera.CFrame.Position-data.position).Magnitude<(light and 60 or 150) and #effects:GetChildren()<(light and 38 or 125) then bursts.emit(data.element,data.position);effect(data) end
 end
end)
