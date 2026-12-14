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
bank.Ambience.Looping=true
play("Ambience",.105)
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
