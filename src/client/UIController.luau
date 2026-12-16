local P=game.Players.LocalPlayer
local T=game:GetService("TweenService")
local Input=game:GetService("UserInputService")
local Nav=game:GetService("GuiService")
local H,U=Color3.fromHex,UDim2.fromScale
local theme=require(script.Parent.InterfaceTheme)
local Art=require(script.Parent.Artwork)
local C={theme=theme}
local function tween(o,t,props)
 if P:GetAttribute("StillUI") then
  for k,v in props do o[k]=v end
 else T:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play() end
end
-- A single alpha mask is shared by every scalable panel and button.
local ok,mask=pcall(function()
 local m=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(64,64)})
 for y=0,63 do
  local dy=math.max(0,15-y,y-48)
  local dx=math.floor(16-math.sqrt(256-dy*dy))
  m:DrawLine(Vector2.new(dx,y),Vector2.new(63-dx,y),Color3.new(1,1,1),0,Enum.ImageCombineType.Overwrite)
 end
 return m
end)
function C.box(p,x,y,w,h,color,button)
 local a=Instance.new(button and "ImageButton" or "ImageLabel")
 a.Position=U(x,y);a.Size=U(w,h);a.BorderSizePixel=0
 if ok and mask then
  a.BackgroundTransparency=1;a.ImageContent=Content.fromObject(mask)
  a.ImageColor3=H(color);a.ScaleType=Enum.ScaleType.Slice
  a.SliceCenter=Rect.new(16,16,48,48);a.SliceScale=.75
 else
  a.BackgroundColor3=H(color);Instance.new("UICorner",a).CornerRadius=UDim.new(0,12)
 end
 a.Parent=p
 return a
end
function C.text(p,s,x,y,w,h,size,color)
 local t=Instance.new("TextLabel")
 t.BackgroundTransparency=1;t.Text=s;t.Size=U(w,h);t.Position=U(x,y)
 t.Font=Enum.Font.BuilderSansBold;t.TextColor3=H(color or theme.paper)
 t.TextScaled=true;t.TextWrapped=true;t.TextXAlignment=Enum.TextXAlignment.Left
 Instance.new("UITextSizeConstraint",t).MaxTextSize=size
 t.Parent=p
 return t
end
function C.button(p,s,x,y,w,h,fn,primary)
 local b=C.box(p,x,y,w,h,primary and theme.gold or theme.surface,true)
 b.Name=s;b.AutoButtonColor=false
 local glow=Instance.new("UIGradient",b)
 glow.Color=ColorSequence.new(H("FFFFFF"),H(primary and "FFB88C" or "ADB2CC"));glow.Rotation=78
 local border=Instance.new("UIStroke",b);border.Color=H(primary and "FFF4C0" or "7886A8");border.Transparency=primary and .19 or .62

 local l=C.text(b,s,.05,.12,.9,.76,21,primary and theme.ink or theme.paper)
 l.TextXAlignment=Enum.TextXAlignment.Center
 local ring=border;ring.Color=H(primary and "FFF4C0" or "9DAACC")
 local function focus(on) tween(ring,.12,{Transparency=on and 0 or .54,Thickness=on and 3 or 1}) end
 b.MouseEnter:Connect(function() focus(true) end)
 b.MouseLeave:Connect(function() focus(Nav.SelectedObject==b) end)
 b.SelectionGained:Connect(function() focus(true) end)
 b.SelectionLost:Connect(function() focus(false) end)
 b.MouseButton1Down:Connect(function() tween(l,.08,{Position=U(.05,.17)}) end)
 b.MouseButton1Up:Connect(function() tween(l,.08,{Position=U(.05,.12)}) end)
 b.Activated:Connect(fn)
 return b,l
end
function C.mount(gui,remote)
 local layer=Instance.new("ScreenGui")
 layer.ClipToDeviceSafeArea=false;layer.Name="FieldNotes";layer.DisplayOrder=25;layer.ResetOnSpawn=false
 layer.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;layer.Parent=gui.Parent
 local menu=C.button(layer,"Menu",.46,.012,.08,.06,function() C.pause() end)
 local root=Instance.new("TextButton",layer)
 root.Size=U(1,1);root.BackgroundColor3=H(theme.ink);root.BackgroundTransparency=.16
 root.Text="";root.AutoButtonColor=false;root.Selectable=false;root.Name="Overlay"
 root.SelectionGroup=true
 for _,d in {"Up","Down","Left","Right"} do root["SelectionBehavior"..d]=Enum.SelectionBehavior.Stop end
 local state={title=true,ready=false,remote=remote}
 local views={Home=require(script.Parent.Home),Settings=require(script.Parent.Settings),Credits=require(script.Parent.Credits),Pause=require(script.Parent.Pause),Results=require(script.Parent.Results)}
 local current
 local function resize()
  local narrow=root.AbsoluteSize.X<root.AbsoluteSize.Y
  if state.panel then
   if current=="Home" and state.cam and state.cam.Parent then
    local vp=state.cam.Parent
    vp.Parent=narrow and state.panel or root
    vp.Position=narrow and U(.62,.01) or U(.49,.1)
    vp.Size=narrow and U(.36,.22) or U(.51,.8)
   end
   state.panel.Size=narrow and U(.94,.77) or U(.48,.88)
   state.panel.Position=narrow and U(.5,.5) or U(current=="Home" and .29 or .5,.5)
  end
  menu.Size=UDim2.fromOffset(76,40);menu.Position=UDim2.new(.5,-38,0,4)
 end
 function state.show(name)
  current=name
  if Nav.SelectedObject then Nav.SelectedObject=nil end
  root:ClearAllChildren();root.Visible=name~=nil
  gui:SetAttribute("Welcome",name~=nil)
  gui.Enabled=not name and not gui:GetAttribute("MapOpen")
  menu.Visible=not name
  state.panel=nil
  if not name then return end
  root.BackgroundTransparency=name=="Home" and .24 or .12
  require(script.Parent.Horizon)(root,name=="Home" and 0 or .44)
  local panel=C.box(root,0,0,1,1,theme.ink);panel.Name=name;panel.AnchorPoint=Vector2.one*.5
  Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(600,712)
  local grad=Instance.new("UIGradient",panel);grad.Color=ColorSequence.new(H("FFFFFF"),H("797EA8"));grad.Rotation=68
  local trim=Instance.new("UIStroke",panel);trim.Color=H(theme.gold);trim.Transparency=.5
  state.panel=panel;resize()
  local scale=Instance.new("UIScale",panel);scale.Scale=.96;tween(scale,.2,{Scale=1})
  local first=views[name](C,panel,state)
  if first then
   task.delay(.1,function()
    if first:IsDescendantOf(root) and root.Visible and first.AbsoluteSize.X>0 then Nav.SelectedObject=first end
   end)
  end
 end
 function state.back() state.show(state.title and "Home" or "Pause") end
 function C.pause()
  if gui:GetAttribute("Bonding") or gui:GetAttribute("Talking") or gui:GetAttribute("InMenu") or gui:GetAttribute("Pack") or gui:GetAttribute("MapOpen") then return end
  if not current then state.show("Pause")
  elseif current=="Settings" or current=="Credits" then state.back()
  elseif not state.title then state.show(nil) end
 end
 root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 Input.InputBegan:Connect(function(i,processed)
  if Input:GetFocusedTextBox() then return end
  local k=i.KeyCode
  if current and (k==Enum.KeyCode.Tab or k==Enum.KeyCode.DPadDown) and not Nav.SelectedObject then
   for _,b in state.panel:GetDescendants() do
    if b:IsA("ImageButton") and b.Selectable then Nav.SelectedObject=b;break end
   end
  end
  if k==Enum.KeyCode.P or k==Enum.KeyCode.ButtonY or (k==Enum.KeyCode.ButtonB and current) then C.pause() end
 end)
 local subtitle=C.text(layer,"",.19,.72,.62,.065,20)
 subtitle.Visible=false;subtitle.BackgroundColor3=H(theme.ink);subtitle.BackgroundTransparency=.08
 subtitle.TextXAlignment=Enum.TextXAlignment.Center
 local serial=0
 state.show("Home")
 remote.OnClientEvent:Connect(function(kind,s)
  if kind=="SkillCue" and P:GetAttribute("Subtitles") and not current then
   serial+=1
   local id=serial
   subtitle.Text=s.species.."  •  "..s.text
   subtitle.Visible=true
   task.delay(2.5,function() if id==serial then subtitle.Visible=false end end)
  end
  if kind~="State" then return end
  if s.creatures and not state.ready then
   state.ready=true;state.returning=#s.creatures>0
   if current=="Home" then state.show("Home") end
  end
  if not current and s.message and (s.message:match("^Victory") or s.message:match("^Creature defeated")) then
   state.result=s.message;state.show("Results")
  end
 end)
 -- Take ownership only during onboarding. Restore the camera before the first world input.
 local worldCam=workspace.CurrentCamera
 local oldType,oldFrame=worldCam.CameraType,worldCam.CFrame
 local intro
 intro=game:GetService("RunService").RenderStepped:Connect(function()
  if not state.title or worldCam~=workspace.CurrentCamera then
   -- Studio can still be on its loading camera when the overlay mounts.
   local hum=P.Character and P.Character:FindFirstChildOfClass("Humanoid")
   if hum then worldCam.CameraSubject=hum end
   worldCam.CameraType=if oldType==Enum.CameraType.Fixed or oldType==Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
   worldCam.CFrame=oldFrame
   intro:Disconnect()
   return
  end
  worldCam.CameraType=Enum.CameraType.Scriptable
  local drift=P:GetAttribute("StillUI") and 0 or math.sin(os.clock()*.12)*6
  worldCam.CFrame=CFrame.lookAt(Vector3.new(10+drift,19,62),Vector3.new(-12,11,-32))
 end)
 local t=0
 local preview
 preview=game:GetService("RunService").RenderStepped:Connect(function(dt)
  if not state.title then preview:Disconnect();return end
  if current~="Home" or not state.cam or not state.cam.Parent then return end
  if not P:GetAttribute("StillUI") then t+=dt end
  for _,v in state.wings do
   v.p.CFrame=v.pivot*CFrame.Angles(0,0,v.side*(.16+.5*math.sin(t*3.1)))*v.pivot:Inverse()*v.cf
  end
  state.cam.CFrame=CFrame.lookAt(Vector3.new(-8+math.sin(t*.35)*1.3,4.5,-13)*state.scale,Vector3.yAxis*2*state.scale)
 end)
end
return C
