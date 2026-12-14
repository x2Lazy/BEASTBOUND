local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local ids=require(RS:WaitForChild("BeastboundShared"):WaitForChild("AudioConfig"))
local output=Instance.new("AudioDeviceOutput",script)
output.Player=player
local bank={}
local last={}
for name,id in pairs(ids) do
 local clip=Instance.new("AudioPlayer")
 clip.Name=name
 clip.Asset="rbxassetid://"..id
 clip.Parent=script
 local wire=Instance.new("Wire",clip)
 wire.SourceInstance=clip
 wire.TargetInstance=output
 bank[name]=clip
end
local function play(name,volume,pitch)
 local clip=bank[name]
 if not clip or os.clock()-(last[name] or -100)<.09 then return end
 last[name]=os.clock()
 clip.Volume=volume
 clip.PlaybackSpeed=pitch or 1
 clip.TimePosition=0
 clip:Play()
end
local atlas=require(RS.BeastboundShared.Atlas)
local function layer(name)
 local a=Instance.new("AudioPlayer",script)
 a.Name=name;a.Looping=true;a.Volume=0
 local wire=Instance.new("Wire",a);wire.SourceInstance=a;wire.TargetInstance=output
 return a
end
local rain=layer("Rain")
rain.Asset="rbxassetid://9112857056"
local tracks={{layer("MusicA"),layer("AirA")},{layer("MusicB"),layer("AirB")}}
local function mix(a,to)
 game:GetService("TweenService"):Create(a,TweenInfo.new(1.8),{Volume=to}):Play()
end
task.spawn(function()
 local id,slot,wet=nil,1,false
 while task.wait(.5) do
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root then continue end
  local region=atlas.region(root.Position.X,root.Position.Z)
  if region~=id then
   local zone=atlas.zones[region]
   id=region
   local old=tracks[slot]
   for _,a in old do mix(a,0) end
   slot=3-slot
   for i,a in tracks[slot] do
    a:Stop()
    a.Asset="rbxassetid://"..(i==1 and zone.music or zone.amb)
    a.Volume=0;a:Play();mix(a,i==1 and .115 or .084)
   end
   task.delay(2,function() if old~=tracks[slot] then for _,a in old do a:Stop() end end end)
  end
  local raining=workspace:GetAttribute("Weather")=="Rain"
  if wet~=raining then
   wet=raining
   if wet then rain:Play() end
   mix(rain,wet and .13 or 0)
   task.delay(2,function() if not wet then rain:Stop() end end)
  end
 end
end)
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,data)
 if kind=="Effect" then
  local cam=workspace.CurrentCamera
  if not cam then return end
  local d=(data.position-cam.CFrame.Position).Magnitude
  if d<80 then play(data.element,.24*(1-d/80),data.size>3 and .9 or 1.1) end
 elseif kind=="CombatNumber" then
  if data.kind=="Heal" or data.kind=="Finish" then play("Chime",.2,1.2)
  else play("Hit",.14,data.kind=="Taken" and .72 or 1.15) end
 elseif kind=="SkillCue" or kind=="Warning" then
  play(data.species,.28,data.species=="Fox" and 1.55 or 1)
 elseif kind=="BondEnd" then
  if data=="Creature bonded!" then play("Chime",.38) else play("Click",.23,.6) end
 elseif kind=="Step" then play("Click",.19,1.25) end
end)
local gui=player:WaitForChild("PlayerGui"):WaitForChild("BeastboundHUD")
gui:WaitForChild("LocalCue").Event:Connect(function(i) play("Chime",.16,({.82,1.05,1.35})[i]) end)
local function bind(v)
 if v:IsA("GuiButton") then v.Activated:Connect(function() play("Click",.12) end) end
end
gui.DescendantAdded:Connect(bind)
for _,v in ipairs(gui:GetDescendants()) do bind(v) end
