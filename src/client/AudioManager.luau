-- Required once by Audio.client. Keep the same approved recordings until new IDs clear moderation.
local function start()
local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local ids=require(RS:WaitForChild("BeastboundShared"):WaitForChild("AudioConfig"))
local output=Instance.new("AudioDeviceOutput",script)
output.Player=player
local buses={}
for _,name in {"Music","SFX","UI","Voice","Ambience"} do
 local group=Instance.new("SoundGroup")
 group.Name=name
 group.Parent=game:GetService("SoundService")
 local fader=Instance.new("AudioFader",script)
 fader.Name=name
 local wire=Instance.new("Wire",fader)
 wire.SourceInstance=fader;wire.TargetInstance=output
 -- SoundGroups mix legacy sounds. AudioPlayers use equivalent wired faders.
 local function update()
  group.Volume=math.clamp(player:GetAttribute("Level"..name) or 1,0,1)
  fader.Volume=group.Volume
 end
 player:GetAttributeChangedSignal("Level"..name):Connect(update)
 update()
 buses[name]=fader
end
local bank={}
local channels={Howl="Voice",Roar="Voice",Wolf="Voice",Fox="Voice",Bear="Voice",Click="UI",Chime="UI",Ambience="Ambience"}
local last={}
for name,id in pairs(ids) do
 local clip=Instance.new("AudioPlayer")
 clip.Name=name
 clip.Asset="rbxassetid://"..id
 clip.Parent=script
 local wire=Instance.new("Wire",clip)
 wire.SourceInstance=clip
 wire.TargetInstance=buses[channels[name] or "SFX"]
 bank[name]=clip
end
local function play(name,volume,pitch)
 local clip=bank[name]
 if not clip or os.clock()-(last[name] or -100)<.09 then return end
 last[name]=os.clock()
 if clip.IsPlaying and name~="Click" and name~="Hit" and os.clock()-(clip:GetAttribute("Began") or -100)<.34 then return end
 clip:SetAttribute("Began",os.clock())
 local active=0
 for _,v in bank do if v.IsPlaying then active+=1 end end
 if active>=8 and not clip.IsPlaying then return end
 clip.Volume=volume
 clip.PlaybackSpeed=pitch or 1
 clip.TimePosition=0
 clip:Play()
end
task.spawn(function()
 local cue=script.Parent:WaitForChild("Resonance"):WaitForChild("Accent",30)
 if not cue then return end
 cue.Event:Connect(function(element,kind,id,pos,boss)
  local cam=workspace.CurrentCamera
  if not cam then return end
  local gain=.22*math.clamp(1-(cam.CFrame.Position-pos).Magnitude/64,0,1)
  if gain<=0 then return end
  if boss=="Azuron" then
   play("Pyro",gain*1.45,.81)
   task.delay(.14,function() play("Fire",gain,.68) end)
   return
  elseif boss=="Fenroth" then
   play("Howl",gain*.85,.82)
   play("Stone",gain,.73)
   return
  elseif kind=="Vortex" then play("Surge",gain,.86)
  elseif kind=="Rain" then play("Flap",gain,.91)
  elseif kind=="Quake" then play("Stone",gain,.71)
  elseif kind=="Dive" then play("Rise",gain*.79,1.22)
  else play(element,gain,.78+.055*(id%8)) end
  if kind=="Halo" or kind=="Quake" or kind=="Breath" then
   task.delay(.13,function() play("Hit",gain*.8,kind=="Breath" and 1.14 or .64) end)
  end
 end)
end)
local atlas=require(RS.BeastboundShared.Atlas)
local function layer(name)
 local a=Instance.new("AudioPlayer",script)
 a.Name=name;a.Looping=true;a.Volume=0
 local wire=Instance.new("Wire",a);wire.SourceInstance=a;wire.TargetInstance=buses[name:sub(1,5)=="Music" and "Music" or "Ambience"]
 return a
end
local rain=layer("Rain")
rain.Asset="rbxassetid://9112857056"
local tracks={{layer("MusicA"),layer("AirA")},{layer("MusicB"),layer("AirB")}}
local function mix(a,to)
 game:GetService("TweenService"):Create(a,TweenInfo.new(1.8),{Volume=to}):Play()
end
local intensity="explore"
local battleUntil=0
local function combatMusic(target)
 if target then
  battleUntil=os.clock()+4
  intensity="combat"
  if target==8 or target==250 or target==251 or target>=121 and target<=126 then intensity="boss" end
 end
end
task.spawn(function()
 local id,slot,wet=nil,1,false
 while task.wait(.5) do
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root then continue end
  local region=atlas.region(root.Position.X,root.Position.Z)
  local mode=os.clock()<battleUntil and intensity or "explore"
  local key=region..mode
  if key~=id then
   local zone=atlas.zones[region]
   id=key
   local old=tracks[slot]
   for _,a in old do mix(a,0) end
   slot=3-slot
   for i,a in tracks[slot] do
    a:Stop()
    local music=mode=="boss" and atlas.zones[7].music or mode=="combat" and atlas.zones[6].music or zone.music
    a.Asset="rbxassetid://"..(i==1 and music or zone.amb)
    a.Volume=0;a:Play();mix(a,i==1 and (mode=="explore" and .115 or .073) or .084)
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
RS:WaitForChild("BeastboundCommand").OnClientEvent:Connect(function(kind,data,medium)
 if kind=="State" then combatMusic(data.target)
 elseif kind=="Arrival" then
  play("Rise",.16,.83)
  task.delay(.62,function() play(medium=="Sky" and "Flap" or medium=="Water" and "Surge" or "Stone",.22,.88) end)
  task.delay(1.21+.17*data,function() play("Shimmer",.14,1.13) end)
 elseif kind=="Recall" then play("Return",.2,.74)
 elseif kind=="Loot" and data.earned then play("Shimmer",.12,1.27)
 elseif kind=="Effect" then
  local cam=workspace.CurrentCamera
  if not cam then return end
  local d=(data.position-cam.CFrame.Position).Magnitude
  if d<80 then play(data.element,.24*(1-d/80),data.size>3 and .9 or 1.1) end
 elseif kind=="CombatNumber" then
  if data.kind=="Finish" then return elseif data.kind=="Heal" then play("Chime",.12,1.2)
  else play("Hit",.14,data.kind=="Taken" and .72 or 1.15) end
 elseif kind=="SkillCue" or kind=="Warning" then
  local def=RS.BeastboundShared and require(RS.BeastboundShared.Bestiary).byName[data.species]
  if def and def.form=="dragon" then play("Roar",.12,.87)
  elseif def and def.form=="bird" then play("Flap",.12,1.14)
  elseif def and (def.form=="hound" or def.form=="cat") then play("Wolf",.14,.96) end
 elseif kind=="BondEnd" then
  if data=="Creature bonded!" then play("Chime",.38) else play("Click",.23,.6) end
 elseif kind=="Step" then play("Click",.19,1.25) end
end)
local gui=player:WaitForChild("PlayerGui"):WaitForChild("BeastboundHUD")
gui:WaitForChild("LocalCue").Event:Connect(function(i) play("Chime",.16,({.82,1.05,1.35})[i]) end)
local roots={BeastboundHUD=true,Skytrail=true,VerdantAtlas=true,FieldNotes=true}
local bound=setmetatable({},{__mode="k"})
local function bind(v)
 if not v:IsA("GuiButton") or bound[v] then return end
 local root=v:FindFirstAncestorWhichIsA("ScreenGui")
 if not root or not roots[root.Name] then return end
 bound[v]=true
 v.MouseEnter:Connect(function() play("Click",.035,1.4) end)
 v.SelectionGained:Connect(function() play("Click",.045,1.35) end)
 v.Activated:Connect(function()
  local confirm=v.Name=="Continue" or v.Name=="Play"
  play(confirm and "Chime" or "Click",.12,v.Name=="Back" and .8 or 1)
 end)
end
local pg=player:WaitForChild("PlayerGui")
pg.DescendantAdded:Connect(bind)
for _,v in pg:GetDescendants() do bind(v) end
end
return start
