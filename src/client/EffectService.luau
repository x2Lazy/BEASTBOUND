-- Local, cosmetic-only bursts. Never infer combat results from these particles.
local Tween=game:GetService("TweenService")
local P=game.Players.LocalPlayer
local service={}
local bursts={
 Fire={"FF9845",16,17,26}, Ice={"94E6FF",13,19,-20},
 Lightning={"FFE280",18,26,-8}, Nature={"9CEC79",12,9,8},
 Bond={"FFE28F",22,13,15}, Break={"FF897D",10,11,-16},
 Progress={"BBFFDB",6,6,6}, Impact={"FFF2DC",8,14,-20},
}
local slots={}
local folder=Instance.new("Folder",workspace)
folder.Name="FieldBursts"
local function slot()
 local p=Instance.new("Part")
 p.Size=Vector3.one*.1;p.Transparency=1;p.Anchored=true
 p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 local a=Instance.new("Attachment",p)
 local e=Instance.new("ParticleEmitter",a)
 e.Enabled=false;e.Rate=0;e.LightEmission=.8
 e.Texture="rbxasset://textures/particles/sparkles_main.dds"
 e.Lifetime=NumberRange.new(.18,.42);e.SpreadAngle=Vector2.new(95,95)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.28),NumberSequenceKeypoint.new(.25,.46),NumberSequenceKeypoint.new(1,0)})
 e.Transparency=NumberSequence.new(.06,1);e.Drag=2
 local l=Instance.new("PointLight",a)
 l.Range=9;l.Shadows=false;l.Brightness=0
 p.Parent=folder
 return {part=p,emitter=e,light=l,busy=0}
end
function service.emit(key,pos)
 local cam=workspace.CurrentCamera
 if not cam then return false end
 local light=P:GetAttribute("ReducedFX")
 local delta=pos-cam.CFrame.Position
 if delta.Magnitude>(light and 60 or 145) or delta:Dot(cam.CFrame.LookVector)<0 then return false end
 local now=os.clock()
 local cell
 for i=1,light and 3 or 8 do
  if not slots[i] then slots[i]=slot() end
  if now>=slots[i].busy then cell=slots[i];break end
 end
 if not cell then return false end
 debug.profilebegin("FieldNotes.Burst")
 local d=bursts[key] or bursts.Impact
 local color=Color3.fromHex(d[1])
 cell.busy=now+.48
 cell.part.Position=pos
 local e=cell.emitter
 -- Reset every property that varies across pooled bursts.
 local bloom=key=="Nature" or key=="Bond"
 local flare=key=="Fire"
 e.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),
  ColorSequenceKeypoint.new(.28,color),
  ColorSequenceKeypoint.new(1,flare and Color3.fromHex("EA3F67") or color:Lerp(Color3.fromHex("8942F6"),.35))
 })
 e.Lifetime=bloom and NumberRange.new(.28,.46) or key=="Lightning" and NumberRange.new(.11,.23) or NumberRange.new(.18,.4)
 e.SpreadAngle=flare and Vector2.new(54,54) or Vector2.new(140,140)
 e.Orientation=key=="Lightning" and Enum.ParticleOrientation.VelocityParallel or Enum.ParticleOrientation.FacingCamera
 e.RotSpeed=bloom and NumberRange.new(-220,220) or NumberRange.new(0)
 e.Drag=key=="Ice" and 4 or 2
 e.Acceleration=Vector3.yAxis*d[4]
 e.Speed=NumberRange.new(.55*d[3],d[3])
 e:Emit(light and math.ceil(d[2]*.3) or d[2])
 if not light and not P:GetAttribute("StillUI") and delta.Magnitude>6 then
  cell.light.Color=color;cell.light.Brightness=1.25
  Tween:Create(cell.light,TweenInfo.new(.16),{Brightness=0}):Play()
 end
 debug.profileend()
 return true
end
return service
