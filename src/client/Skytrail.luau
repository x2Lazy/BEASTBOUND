local Input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local RS=game.ReplicatedStorage.BeastboundShared
local Rig=require(RS.PreviewRig)
local U,H,V=UDim2.fromScale,Color3.fromHex,Vector3
local Sky={}
local Art=require(script.Parent.Artwork)
local function card(p,name,x,y,w,h,c,kind)
 local a=Instance.new(kind or "Frame")
 a.Name=name;a.Position=U(x,y);a.Size=U(w,h);a.BackgroundColor3=H(c);a.BorderSizePixel=0
 Instance.new("UICorner",a).CornerRadius=UDim.new(0,16)
 local st=Instance.new("UIStroke",a);st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;st.Color=H("54948A");st.Thickness=1.4
 local g=Instance.new("UIGradient",a);g.Rotation=70;g.Color=ColorSequence.new(H("FFFFFF"),H("B1C9D1"))
 a.Parent=p;return a
end
local function title(p,s,x,y,w,h,c)
 local l=Instance.new("TextLabel",p);l.BackgroundTransparency=1;l.Text=s;l.Font=Enum.Font.GothamBlack
 l.TextScaled=true;l.TextWrapped=true;l.TextColor3=H(c or "FFFFFF")
 l.Size=U(w,h);l.Position=U(x,y)
 Instance.new("UITextSizeConstraint",l).MaxTextSize=26
 return l
end
local function button(p,s,x,y,w,h,c,cb)
 local btn=card(p,s,x,y,w,h,c,"TextButton");btn.Text=""
 local l=title(btn,s,.06,.13,.88,.72);l:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=21
 local scale=Instance.new("UIScale",btn)
 local function size(v) Tween:Create(scale,TweenInfo.new(.14),{Scale=v}):Play() end
 btn.MouseEnter:Connect(function() size(1.035) end);btn.MouseLeave:Connect(function() size(1) end)
 btn.Activated:Connect(cb);return l
end
local function enter(a)
 local s=a:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",a)
 s.Scale=.86;Tween:Create(s,TweenInfo.new(.27,Enum.EasingStyle.Back),{Scale=1}):Play()
end
function Sky.inspect(vp,rig,cam)
 vp.Active=true
 local drag,old,yaw,tilt,dist=nil,nil,.78,.19,14
 local function aim()
  local center=V.new(0,2.4,0)*rig.scale
  cam.CFrame=CFrame.lookAt(center+V.new(math.sin(yaw),tilt,-math.cos(yaw))*rig.scale*dist,center)
 end
 local function update(io)
  if io.UserInputType==Enum.UserInputType.MouseWheel then dist=math.clamp(dist-io.Position.Z,6,22);aim()
  elseif drag and (io==drag or io.UserInputType==Enum.UserInputType.MouseMovement) then
   local d=io.Position-old;old=io.Position;yaw-=d.X*.013;tilt=math.clamp(tilt+d.Y*.008,-.48,1);aim()
  end
 end
 vp.InputBegan:Connect(function(io)
  if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then drag=io;old=io.Position end
 end)
 vp.InputChanged:Connect(update)
 local conn=Input.InputEnded:Connect(function(io) if io==drag or io.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end end)
 vp.Destroying:Connect(function() conn:Disconnect() end)
 button(vp,"+",.89,.15,.09,.27,"209FFF",function() dist=math.max(6,dist-2);aim() end)
 button(vp,"−",.89,.52,.09,.27,"209FFF",function() dist=math.min(22,dist+2);aim() end)
end
local function emblem(p,id)
 if Art.add(p,id,U(.04,.265),U(.92,.415)) then return end
 if require(script.Parent.ForgeIcons)(p,id) then return end
 local vp=Instance.new("ViewportFrame",p);vp.BackgroundTransparency=1;vp.Size=U(.94,.41);vp.Position=U(.03,.25)
 vp.Ambient=H("C8DCF8");vp.LightColor=H("FFECCE")
 local camera=Instance.new("Camera",vp);camera.CFrame=CFrame.lookAt(V.new(1.3,1.3,6),V.zero);camera.FieldOfView=43;vp.CurrentCamera=camera
 require(RS.Charms)(vp,id,1,CFrame.identity)
end
function Sky.start(gui,remote)
 local screen=Instance.new("ScreenGui",gui.Parent);screen.IgnoreGuiInset=true;screen.Name="Skytrail";screen.ResetOnSpawn=false;screen.DisplayOrder=15
 local welcome=card(screen,"Welcome",0,0,1,1,"258CDF")
 welcome:FindFirstChildOfClass("UICorner"):Destroy()
 local bg=Art.add(welcome,"Valley",U(0,0),U(1,1))
 if not bg then
  local vp=Instance.new("ViewportFrame",welcome);vp.Size=U(.5,.84);vp.Position=U(.49,.09);vp.BackgroundTransparency=1
  local pet=Rig.new("Sabertooth",H("FFBC54"),409)
  Rig.pose(pet,V.zero,0,false,false,0);pet.model.Parent=vp
  local cam=Instance.new("Camera",vp);cam.FieldOfView=43;vp.CurrentCamera=cam
  cam.CFrame=CFrame.lookAt(V.new(-6,5,-9)*pet.scale,V.yAxis*2*pet.scale)
 end
 local veil=Instance.new("Frame",welcome);veil.BorderSizePixel=0;veil.BackgroundColor3=H("041C23");veil.Size=U(1,1)
 local wash=Instance.new("UIGradient",veil)
 wash.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(.32,.36),NumberSequenceKeypoint.new(.65,1),NumberSequenceKeypoint.new(1,1)})
 local function heading(t,y,w,h,color,cap)
  local l=title(welcome,t,.063,y,w,h,color);l.TextXAlignment=Enum.TextXAlignment.Left
  l:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=cap
  return l
 end
 heading("O A K H E A R T     /     0 . 4 1 1",.259,.435,.036,"FFCB60",18)
 local logo=heading("BEASTBOUND",.305,.454,.137,"FFF6D7",112)
 local shine=Instance.new("UIGradient",logo);shine.Rotation=90;shine.Color=ColorSequence.new(H("FFFFFF"),H("FFC569"))
 local hint=heading("Gathering companions…",.458,.38,.086,"C9F4E3",25)
 local ready=false
 local play=button(welcome,"LOADING",.064,.592,.166,.086,"FFCB60",function()
  if not ready then return end
  gui:SetAttribute("Welcome",false);welcome:Destroy();Art.releaseValley()
 end)
 play.TextColor3=H("113238")
 gui:SetAttribute("Welcome",true)
 local help=button(welcome,"How to play",.241,.592,.166,.086,"AAEFD4",function()
  hint.Text="Find a gentle beast. Tap Tame, watch the calls and repeat them in order."
 end)
 help.TextColor3=H("103238")
 heading("THE LIVING KINGDOM",.902,.38,.032,"AEE7CF",14)
 play.Parent:FindFirstChildOfClass("UIStroke").Color=H("FFECAE")
 for i=1,15 do
  local mote=Instance.new("Frame",welcome)
  mote.BorderSizePixel=0;mote.BackgroundColor3=H("FFEB94");mote.Rotation=45
  mote.Position=U(.46+(i*.19)%.53,.68+(i*.173)%.31);mote.Size=UDim2.fromOffset(2+i%4,2+i%4)
  Tween:Create(mote,TweenInfo.new(3+i%5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=mote.Position-UDim2.fromScale(.02,.13),BackgroundTransparency=1}):Play()
 end
 local shade=Instance.new("Frame",screen)
 shade.Size=U(1,1);shade.BackgroundColor3=H("091534");shade.BackgroundTransparency=.33
 shade.Visible=false;shade.Active=true
 local pack=card(screen,"Pack",.5,.5,.82,.75,"123540");pack.Visible=false
 local headingLabel=title(pack,"Companion pack",.05,.055,.77,.082,"FFF3CA")
 headingLabel.TextXAlignment=Enum.TextXAlignment.Left;headingLabel:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=36
 Art.add(pack,"Pack",U(.765,.035),U(.1,.138))
 local sub=title(pack,"",.05,.16,.88,.062,"ACD5D0");sub.TextXAlignment=Enum.TextXAlignment.Left;sub:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=16
 pack:GetPropertyChangedSignal("Visible"):Connect(function() shade.Visible=pack.Visible end)
 local function close() pack.AnchorPoint=Vector2.new(.5,.5);Instance.new("UISizeConstraint",pack).MaxSize=Vector2.new(930,565);pack.Visible=false;gui:SetAttribute("Pack",false) end
 button(pack,"×",.885,.036,.075,.115,"FE575A",close)
 local open=button(gui,"Pack",.867,.362,.115,.06,"174A52",function()
  if gui:GetAttribute("Talking") or gui:GetAttribute("Bonding") or gui:GetAttribute("InMenu") then return end
  if pack.Visible then close() else pack.Visible=true;gui:SetAttribute("Pack",true);enter(pack) end
 end)
 open.Parent.Size=UDim2.fromOffset(108,42)
 open.Parent.Position=UDim2.new(1,-120,0,11)
 open.Position=U(.33,.1);open.Size=U(.63,.8);open:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=15
 Art.add(open.Parent,"Pack",U(.045,.12),U(.3,.76))
 local ids={"Bell","Sun","Prism"}
 local labels={}
 for i,id in ipairs(ids) do
  local tile=card(pack,id,.035+(i-1)*.315,.27,.296,.67,({"205C6C","975631","584887"})[i])
  title(tile,({"Trail Bell","Sun Crest","Star Prism"})[i],.04,.046,.92,.12)
  title(tile,({"Starter","3 gate seals","7 gate seals"})[i],.06,.177,.88,.08,"FFDB88")
  emblem(tile,id)
  labels[i]=button(tile,"EQUIP",.08,.725,.84,.19,"14896F",function()
   if labels[i].Text~="LOCKED" then remote:FireServer("Charm",labels[i].Text=="REMOVE" and "None" or id) end
  end)
 end
 local current
 remote.OnClientEvent:Connect(function(kind,s)
  if kind=="Bond" or kind=="Ranger" or kind=="Market" then close() end
  if kind~="State" then return end
  if s.creatures then current=s.creatures[s.active] end
  if not ready then
   ready=true;play.Text="Play";hint.Text="Your adventure starts in Oakheart."
  end
  local count=0
  for _ in pairs(s.seals or {}) do count+=1 end
  sub.Text=current and (current.species.."   •   Cosmetic charms   •   "..count.." / 7 seals") or "Bond a companion to equip charms."
  for i,v in ipairs(labels) do v.Text=(not current or count<({0,3,7})[i]) and "LOCKED" or current.charm==ids[i] and "REMOVE" or "EQUIP"
   v.Parent.BackgroundColor3=H(v.Text=="LOCKED" and "394959" or v.Text=="REMOVE" and "E55E47" or "14896F")
  end
 end)
 local function visibility() open.Parent.Visible=not gui:GetAttribute("InMenu") and not gui:GetAttribute("Bonding") and not gui:GetAttribute("Talking") end
 for _,key in {"InMenu","Bonding","Talking"} do gui:GetAttributeChangedSignal(key):Connect(visibility) end
end
return Sky
