local player=game.Players.LocalPlayer
local rng=Random.new(405)
local function localPart(name)
 local p=Instance.new("Part")
 p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p.CastShadow=false;p.Parent=workspace
 return p
end
local cloud=localPart("Rain volume")
cloud.Size=Vector3.new(65,1,65);cloud.Transparency=1
local drops=Instance.new("ParticleEmitter",cloud)
drops.Enabled=false;drops.Texture="rbxasset://textures/particles/sparkles_main.dds"
drops.Orientation=Enum.ParticleOrientation.VelocityParallel
drops.EmissionDirection=Enum.NormalId.Bottom
drops.Speed=NumberRange.new(62,74);drops.Acceleration=Vector3.new(20,-42,3)
drops.Lifetime=NumberRange.new(.47,.64);drops.Rate=330;drops.Size=NumberSequence.new(.22)
drops.Squash=NumberSequence.new(-2.8);drops.Transparency=NumberSequence.new(.26,.75)
drops.Color=ColorSequence.new(Color3.fromRGB(165,202,226))
local blades={}
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.Terrain}
for i=1,112 do
 local p=localPart("Meadow grass")
 p.Size=Vector3.new(.14,rng:NextNumber(.65,1.55),.12)
 p.Color=Color3.fromRGB(rng:NextInteger(78,132),rng:NextInteger(139,183),63)
 p.Material=Enum.Material.Grass;p.Transparency=1
 blades[i]={p=p}
end
local timer,check=0,0
local plants,poses={},{}
game:GetService("RunService").Heartbeat:Connect(function(dt)
 timer+=dt
 if timer<.055 then return end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root then return end
 check+=timer;timer=0
 local now=os.clock()
 local pos=root.Position
 cloud.Position=pos+Vector3.new(-3,28,0)
 local wet=workspace:GetAttribute("Weather")=="Rain"
 local reduced=player:GetAttribute("ReducedFX")
 drops.Rate=reduced and 65 or 330
 if check>.26 then
  check=0
  local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Exclude
  cast.FilterDescendantsInstances={player.Character};cast.RespectCanCollide=true
  drops.Enabled=wet and not workspace:Raycast(pos,Vector3.yAxis*31,cast)
 end
 table.clear(plants);table.clear(poses)
 for i,b in ipairs(blades) do
  if reduced and i>32 then
   if b.base then b.base=nil;b.p.Transparency=1 end
   continue
  end
  if not b.base or (pos-b.base).Magnitude>40 then
   local point=pos+Vector3.new(rng:NextNumber(-25,25),15,rng:NextNumber(-25,25))
   local hit=workspace:Raycast(point,Vector3.yAxis*-40,params)
   b.base=hit and hit.Position or point-Vector3.yAxis*15
   b.p.Transparency=hit and (hit.Material==Enum.Material.Grass or hit.Material==Enum.Material.LeafyGrass) and 0 or 1
  end
  if b.p.Transparency==0 then
   local sway=math.sin(now*2.8+b.base.X*.2+b.base.Z*.26)*(wet and .4 or .18)
   plants[#plants+1]=b.p
   poses[#poses+1]=CFrame.new(b.base)*CFrame.Angles(.13*math.sin(i),0,.15+sway)*CFrame.new(0,b.p.Size.Y*.5,0)
  end
 end
 if #plants>0 then workspace:BulkMoveTo(plants,poses,Enum.BulkMoveMode.FireCFrameChanged) end
end)

-- Synchronized meteor showers above the open sky. Suppress them beneath the map.
task.spawn(function()
 local tween=game:GetService("TweenService")
 while true do
  task.wait(1)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local t=workspace:GetServerTimeNow()
  if not root or root.Position.Y< -30 or player:GetAttribute("ReducedFX") or t%150>19 then continue end
  local start=root.Position+Vector3.new(rng:NextNumber(-100,100),110,rng:NextNumber(-110,110))
  local finish=start+Vector3.new(64,-65,24)
  local meteor=localPart("Starfall");meteor.Material=Enum.Material.Neon;meteor.Color=Color3.fromHex("FFE088")
  meteor.CFrame=CFrame.lookAt(start,finish);meteor.Size=Vector3.new(.52,.52,8);meteor.Transparency=0
  tween:Create(meteor,TweenInfo.new(1.05),{Position=finish,Transparency=1}):Play()
  game.Debris:AddItem(meteor,1.2)
 end
end)
