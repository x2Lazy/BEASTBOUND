-- Client playtest only. Stand near the chosen view, enable Always high and close the title.
-- Pass "oak", "lake" or "sky". Focus Studio before sampling and keep it visible.
return function(scene,seconds)
 local V=Vector3.new
 local shots={
  oak=CFrame.lookAt(V(8,14,42),V(0,4,-25)),
  lake=CFrame.lookAt(V(918,17,1570),V(990,6,1634)),
  sky=CFrame.lookAt(V(0,230,0),V(0,400,1)),
 }
 local shot=assert(shots[scene])
 local p=game.Players.LocalPlayer
 local camera=workspace.CurrentCamera
 local stats=game:GetService("Stats")
 local input=game:GetService("UserInputService")
 local frames,cpu,gpu={},{},{}
 local oldType,oldCF=camera.CameraType,camera.CFrame
 local view=camera.ViewportSize
 local reason,connection
 local function check()
  if camera.ViewportSize~=view or camera.CFrame~=shot then reason="Camera or viewport changed" end
  if not p:GetAttribute("FullWildlife") or p:GetAttribute("ReducedFX") then reason="Use full detail" end
  if p.PlayerGui.FieldNotes.Overlay.Visible then reason="Close the title" end
  if scene~="sky" and (p.Character:GetPivot().Position-shot.Position).Magnitude>160 then reason="Move closer to shot" end
 end
 local focus=input.WindowFocusReleased:Connect(function() reason="Studio lost focus" end)
 local ok,result=pcall(function()
  camera.CameraType=Enum.CameraType.Scriptable
  camera.CFrame=shot
  task.wait(1.4)
  check()
  assert(not reason,reason or "")
  local start=os.clock()
  connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
   frames[#frames+1]=dt*1000
   cpu[#cpu+1]=stats.RenderCPUFrameTime*1000
   gpu[#gpu+1]=stats.RenderGPUFrameTime*1000
  end)
  repeat task.wait(.25);check() until reason or os.clock()-start>=(seconds or 30)
  local elapsed=os.clock()-start
  connection:Disconnect()
  assert(not reason,reason or "")
  assert(#frames>0)
  local function pct(a)
   table.sort(a)
   return {median=a[math.ceil(#a*.5)],p95=a[math.ceil(#a*.95)],p99=a[math.ceil(#a*.99)]}
  end
  local render=stats.Render
  local function size(name)
   for _,group in {render,stats.RenderBreakdown,stats.FrameRateManager} do
    local v=group:FindFirstChild(name)
    if v then return v:GetValueString() end
   end
   return "unknown"
  end
  return {scene=scene,viewport=tostring(view),width=size("FramebufferWidth"),height=size("FramebufferHeight"),
   weather=workspace:GetAttribute("Weather"),fps=#frames/elapsed,frames=#frames,frame=pct(frames),cpu=pct(cpu),gpu=pct(gpu)}
 end)
 if connection then connection:Disconnect() end
 focus:Disconnect()
 camera.CFrame=oldCF
 camera.CameraType=oldType
 assert(ok,result)
 return result
end
