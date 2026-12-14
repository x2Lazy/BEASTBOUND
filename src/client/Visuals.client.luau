local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local world=workspace:WaitForChild("BeastboundRuntime")
local rigs={}
local function register(m)
 if not m:IsA("Model") or not m:GetAttribute("CreatureRig") then return end
 local root=m:WaitForChild("Root",5);if not root then return end
 local r={root=root,cf=root.CFrame,parts={},phase=0,speed=0,scale=m:GetAttribute("Scale") or 1};rigs[m]=r
 local function add(p) if p:IsA("BasePart") and p:GetAttribute("Rest") then r.parts[p]={cf=p:GetAttribute("Rest"),group=p:GetAttribute("Group")} end end
 for _,p in ipairs(m:GetChildren()) do add(p) end;m.ChildAdded:Connect(add)
end
world.ChildAdded:Connect(function(m) task.spawn(register,m) end);for _,m in ipairs(world:GetChildren()) do task.spawn(register,m) end
Run.RenderStepped:Connect(function(dt)
 dt=math.min(dt,.1)
 for m,r in pairs(rigs) do
  if not m.Parent then rigs[m]=nil;continue end
  local target=r.root.CFrame;local old=r.cf.Position
  if (target.Position-old).Magnitude>35 then r.cf=target else r.cf=r.cf:Lerp(target,1-math.exp(-18*dt)) end
  local d=r.cf.Position-old;local speed=Vector3.new(d.X,0,d.Z).Magnitude/math.max(dt,.001);r.speed+=(math.min(speed,30)-r.speed)*(1-math.exp(-9*dt));local gait=math.clamp(r.speed/7,0,1);r.phase+=dt*r.speed*1.65
  local sc=r.scale;local base=r.cf*CFrame.new(0,-1.7*sc,0);local age=workspace:GetServerTimeNow()-(m:GetAttribute("AttackAt") or -100);local strike,shift=0,0
  -- Wind up, make contact at the server's hit time, then ease back.
  if age>=0 and age<.65 then
   if m:GetAttribute("WildIndex") then
    strike=math.max(0,1-age/.42)^2
   elseif age<.2 then
    strike=-.38*math.sin(age/.2*math.pi*.5)
   elseif age<.31 then
    local t=(age-.2)/.11
    strike=-.38+1.38*t*t*(3-2*t)
   else
    strike=.5+.5*math.cos(math.pi*(age-.31)/.34)
   end
   local reach=m.Name=="Bear" and .46 or m.Name=="Fox" and .84 or .66
   shift=strike*reach
   base*=CFrame.new(0,0,-shift*sc)
  end
  local bob=math.sin(r.phase*2)*.045*gait*sc+math.sin(os.clock()*2)*.018*sc
  for p,v in pairs(r.parts) do if not p.Parent then r.parts[p]=nil;continue end
   local g=v.group;local off=CFrame.new(0,bob,0)
   if g=="head" then local pivot=Vector3.new(0,2.6,-1.3)*sc;off*=CFrame.new(pivot)*CFrame.Angles(-strike*.48+math.sin(r.phase)*.035*gait,0,0)*CFrame.new(-pivot)
   elseif g=="tail" then local pivot=Vector3.new(0,2,1.8)*sc;off*=CFrame.new(pivot)*CFrame.Angles(0,math.sin(os.clock()*2+r.phase*.3)*.22,0)*CFrame.new(-pivot)
   elseif g and g~="body" then
    local x,z=string.match(g,"([^:]+):([^:]+)")
    x=tonumber(x)
    z=tonumber(z)
    if x and z then
     local pivot=Vector3.new(x*.72,1.8,z)*sc
     local phase=r.phase+(x*z>0 and math.pi or 0)
     local swing=math.sin(phase)*.43*gait
     local lift=math.max(0,math.cos(phase))*.14*gait*sc
     -- Counter the body's forward travel around the hip, keeping grounded paws fixed.
     local brace=-math.asin(shift/1.62)
     local drop=1.62*(1-math.cos(brace))*sc
     off*=CFrame.new(0,lift-drop,0)*CFrame.new(pivot)*CFrame.Angles(swing+brace,0,0)*CFrame.new(-pivot)
    end
   end
   p.CFrame=base*off*v.cf
  end
 end
end)
local effects=Instance.new("Folder")
effects.Name="LocalCombatEffects"
effects.Parent=workspace
local function piece(size,cf,color,shape)
 local p=Instance.new("Part")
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
 Debris:AddItem(part,duration+(delayTime or 0)+.08)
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
local function effect(data)
 local pos,color,radius=data.position,data.color,data.size
 local element=data.element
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
 local anchor=piece(Vector3.one*.1,CFrame.new(data.position),Color3.new())
 anchor.Transparency=1
 local gui=Instance.new("BillboardGui")
 gui.Name="CombatNumber"
 gui.Size=UDim2.fromOffset(156,44)
 gui.AlwaysOnTop=true
 gui.StudsOffset=Vector3.new((lane-1)*1.3,0,0)
 gui.Parent=anchor
 local text=Instance.new("TextLabel")
 text.BackgroundTransparency=1
 text.Size=UDim2.fromScale(1,1)
 text.Font=Enum.Font.GothamBold
 text.TextSize=data.kind=="Finish" and 30 or 23
 text.TextColor3=palette[data.kind]
 text.TextStrokeTransparency=.16
 local prefix=({Heal="+",Guard="Guard  −",Taken="−",Finish="KO  "})[data.kind] or ""
 local amount=math.round(data.amount*10)/10
 text.Text=prefix..(amount==0 and "<0.1" or tostring(amount))
 text.Parent=gui
 Tween:Create(gui,TweenInfo.new(.78,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
  {StudsOffset=gui.StudsOffset+Vector3.new((lane-1)*.45,2.3,0)}):Play()
 Tween:Create(text,TweenInfo.new(.33,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,0,false,.42),
  {TextTransparency=1,TextStrokeTransparency=1}):Play()
 Debris:AddItem(anchor,.82)
end
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,data)
 if kind=="CombatNumber" then number(data)
 elseif kind=="Effect" then
  local camera=workspace.CurrentCamera
  if camera and (camera.CFrame.Position-data.position).Magnitude<150 and #effects:GetChildren()<125 then effect(data) end
 end
end)
