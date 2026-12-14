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
  local sc=r.scale;local base=r.cf*CFrame.new(0,-1.7*sc,0);local age=workspace:GetServerTimeNow()-(m:GetAttribute("AttackAt") or -100);local strike=age>=0 and age<.65 and (age<.25 and -age/.25*.45 or math.sin(math.pi*(age-.25)/.4)) or 0
  local bob=math.sin(r.phase*2)*.045*gait*sc+math.sin(os.clock()*2)*.018*sc
  for p,v in pairs(r.parts) do if not p.Parent then r.parts[p]=nil;continue end
   local g=v.group;local off=CFrame.new(0,bob,0)
   if g=="head" then local pivot=Vector3.new(0,2.6,-1.3)*sc;off*=CFrame.new(pivot)*CFrame.Angles(-strike*.48+math.sin(r.phase)*.035*gait,0,0)*CFrame.new(-pivot)
   elseif g=="tail" then local pivot=Vector3.new(0,2,1.8)*sc;off*=CFrame.new(pivot)*CFrame.Angles(0,math.sin(os.clock()*2+r.phase*.3)*.22,0)*CFrame.new(-pivot)
   elseif g and g~="body" then local x,z=string.match(g,"([^:]+):([^:]+)");x=tonumber(x);z=tonumber(z);if x and z then local pivot=Vector3.new(x*.72,1.8,z)*sc;local phase=r.phase+(x*z>0 and math.pi or 0);local swing=math.sin(phase)*.43*gait;local lift=math.max(0,math.cos(phase))*.14*gait*sc;off*=CFrame.new(0,lift,0)*CFrame.new(pivot)*CFrame.Angles(swing,0,0)*CFrame.new(-pivot) end end
   p.CFrame=base*off*v.cf
  end
 end
end)
local function effect(data)
 local pos,color,size=data.position,data.color,data.size
 local function part(shape,sz,cf,c) local p=Instance.new("Part");p.Shape=shape;p.Size=sz;p.CFrame=cf;p.Color=c;p.Material=Enum.Material.Neon;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Parent=workspace;return p end
 local element=data.element;local ring=part(Enum.PartType.Cylinder,Vector3.new(.08,1,1),CFrame.new(pos-Vector3.new(0,.7,0))*CFrame.Angles(0,0,math.pi/2),color);ring.Transparency=.35;Tween:Create(ring,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(.05,size*2,size*2),Transparency=1}):Play();Debris:AddItem(ring,.5)
 for i=1,18 do local angle=i*math.pi*2/18;local dir=Vector3.new(math.cos(angle),.5,math.sin(angle));local shape=element=="Fire" and Enum.PartType.Ball or Enum.PartType.Block;local sz=element=="Ice" and Vector3.new(.35,2,.35) or element=="Lightning" and Vector3.new(.08,.08,2.5) or element=="Nature" and Vector3.new(.5,.12,.8) or Vector3.new(.4,.4,.4);local p=part(shape,sz,CFrame.lookAt(pos,pos+dir),color);Tween:Create(p,TweenInfo.new(.35),{Position=pos+dir*size,Transparency=1,Size=Vector3.new(.04,.04,.15)}):Play();Debris:AddItem(p,.4) end
end
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,data) if kind=="Effect" then effect(data) end end)
