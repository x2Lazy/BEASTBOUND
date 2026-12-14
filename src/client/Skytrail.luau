local Input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local RS=game.ReplicatedStorage.BeastboundShared
local Rig=require(RS.PreviewRig)
local U,H,V=UDim2.fromScale,Color3.fromHex,Vector3
local Sky={}
local function card(p,name,x,y,w,h,c,kind)
 local a=Instance.new(kind or "Frame")
 a.Name=name;a.Position=U(x,y);a.Size=U(w,h);a.BackgroundColor3=H(c);a.BorderSizePixel=0
 Instance.new("UICorner",a).CornerRadius=UDim.new(.1,0)
 local st=Instance.new("UIStroke",a);st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;st.Color=H("10224B");st.Thickness=3
 local g=Instance.new("UIGradient",a);g.Rotation=70;g.Color=ColorSequence.new(H("FFFFFF"),H("8891EF"))
 a.Parent=p;return a
end
local function title(p,s,x,y,w,h,c)
 local l=Instance.new("TextLabel",p);l.BackgroundTransparency=1;l.Text=s;l.Font=Enum.Font.GothamBlack
 l.TextScaled=true;l.TextWrapped=true;l.TextColor3=H(c or "FFFFFF")
 l.Size=U(w,h);l.Position=U(x,y)
 local st=Instance.new("UIStroke",l);st.Color=H("122146");st.Thickness=1.75
 return l
end
local function button(p,s,x,y,w,h,c,cb)
 local btn=card(p,s,x,y,w,h,c,"TextButton");btn.Text=""
 local l=title(btn,s,.06,.13,.88,.72)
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
 local function sparkle(x,y,s,c)
  for i=0,1 do
   local glint=Instance.new("Frame",welcome)
   glint.AnchorPoint=Vector2.new(.5,.5);glint.Position=U(x,y);glint.BorderSizePixel=0
   glint.Size=UDim2.fromOffset(i==1 and s or s*.16,i==1 and s*.16 or s)
   glint.Rotation=12;glint.BackgroundColor3=H(c)
  end
 end
 local burst=Instance.new("Frame",welcome);burst.Size=U(1,1);burst.BackgroundTransparency=1;burst.ClipsDescendants=true
 for i=1,18 do
  local ray=Instance.new("Frame",burst);ray.BorderSizePixel=0;ray.AnchorPoint=Vector2.new(.5,.5)
  ray.Position=U(.765,.48);ray.Rotation=i*10;ray.Size=U(2,.037);ray.BackgroundColor3=H("94FFFF")
  ray.BackgroundTransparency=.925
 end
 for i=1,3 do
  local disk=Instance.new("Frame",welcome);disk.BorderSizePixel=0;disk.Position=U(.761,.5);disk.AnchorPoint=Vector2.new(.5,.5)
  disk.Size=U(.48-i*.032,.84-i*.05);disk.BackgroundColor3=H(i==2 and "FFE675" or "63DBFF")
  disk.BackgroundTransparency=i==1 and .57 or .09
  Instance.new("UIAspectRatioConstraint",disk);Instance.new("UICorner",disk).CornerRadius=UDim.new(1,0)
 end
 for i=1,14 do
  local a=i*math.pi/7
  sparkle(.764+.215*math.sin(a),.5+.384*math.cos(a),i%2==0 and 19 or 10,i%2==0 and "FFF9AD" or "D1FEFF")
 end
 local vp=Instance.new("ViewportFrame",welcome);vp.Size=U(.475,.78);vp.Position=U(.522,.11);vp.BackgroundTransparency=1
 vp.Ambient=H("C8DCF8");vp.LightColor=H("FFF4D3");vp.LightDirection=V.new(-1,-1,1)
 local pet=Rig.new("Sabertooth",H("FFBC54"),409)
 Rig.pose(pet,V.zero,0,false,false,0);pet.model.Parent=vp
 local cam=Instance.new("Camera",vp);cam.FieldOfView=43;vp.CurrentCamera=cam
 local focus=V.new(0,2.1,0)*pet.scale
 cam.CFrame=CFrame.lookAt(focus+V.new(-6,3,-9)*pet.scale,focus)
 local ribbon=card(welcome,"Edition",.065,.184,.35,.073,"10254C")
 title(ribbon,"THE LIVING KINGDOM",.04,.12,.92,.76,"ABFFFF")
 title(welcome,"BEASTBOUND",.048,.273,.478,.135,"FFDE53")
 local hint=title(welcome,"Gathering companions…",.065,.447,.41,.104)
 local ready=false
 local play=button(welcome,"LOADING",.065,.63,.224,.126,"2FD777",function()
  if not ready then return end
  gui:SetAttribute("Welcome",false);welcome:Destroy()
 end)
 gui:SetAttribute("Welcome",true)
 button(welcome,"HOW TO PLAY",.31,.63,.206,.126,"AB5AF6",function() hint.Text="Find a gentle beast. Tap Tame, watch the calls and repeat them in order." end)
 title(welcome,"v0.410    •    OAKHEART",.06,.905,.27,.037)
 local spin=game:GetService("RunService").RenderStepped:Connect(function()
  local t=os.clock()
  cam.CFrame=CFrame.lookAt(focus+V.new(-6+math.sin(t*.74)*1.1,3+math.cos(t)*.23,-9)*pet.scale,focus)
 end)
 welcome.Destroying:Connect(function() spin:Disconnect() end)
 enter(welcome)
 local shade=Instance.new("Frame",screen)
 shade.Size=U(1,1);shade.BackgroundColor3=H("091534");shade.BackgroundTransparency=.33
 shade.Visible=false;shade.Active=true
 local pack=card(screen,"Pack",.085,.115,.83,.77,"244D9C");pack.Visible=false
 title(pack,"COMPANION PACK",.045,.04,.7,.105,"FFDE53")
 local sub=title(pack,"",.055,.158,.85,.075)
 pack:GetPropertyChangedSignal("Visible"):Connect(function() shade.Visible=pack.Visible end)
 local function close() pack.Visible=false;gui:SetAttribute("Pack",false) end
 button(pack,"×",.885,.036,.075,.115,"FE575A",close)
 local open=button(gui,"Pack",.867,.362,.115,.06,"AB55FA",function()
  if gui:GetAttribute("Talking") or gui:GetAttribute("Bonding") or gui:GetAttribute("InMenu") then return end
  if pack.Visible then close() else pack.Visible=true;gui:SetAttribute("Pack",true);enter(pack) end
 end)
 local ids={"Bell","Sun","Prism"}
 local labels={}
 for i,id in ipairs(ids) do
  local tile=card(pack,id,.035+(i-1)*.315,.27,.296,.67,({"199AFF","FF803B","9954FA"})[i])
  title(tile,({"Trail Bell","Sun Crest","Star Prism"})[i],.04,.046,.92,.12)
  title(tile,({"Starter","3 gate seals","7 gate seals"})[i],.06,.177,.88,.08,"FFEF98")
  emblem(tile,id)
  labels[i]=button(tile,"EQUIP",.08,.725,.84,.19,"28C88E",function()
   if labels[i].Text~="LOCKED" then remote:FireServer("Charm",labels[i].Text=="REMOVE" and "None" or id) end
  end)
 end
 local current
 remote.OnClientEvent:Connect(function(kind,s)
  if kind=="Bond" or kind=="Ranger" or kind=="Market" then close() end
  if kind~="State" then return end
  if s.creatures then current=s.creatures[s.active] end
  if not ready then
   ready=true;play.Text="PLAY";hint.Text="Your adventure starts in Oakheart."
  end
  local count=0
  for _ in pairs(s.seals or {}) do count+=1 end
  sub.Text=current and (current.species.."   •   Cosmetic charms   •   "..count.." / 7 seals") or "Bond a companion to equip charms."
  for i,v in ipairs(labels) do v.Text=(not current or count<({0,3,7})[i]) and "LOCKED" or current.charm==ids[i] and "REMOVE" or "EQUIP"
   v.Parent.BackgroundColor3=H(v.Text=="LOCKED" and "66708C" or v.Text=="REMOVE" and "E55E47" or "28C88E")
  end
 end)
 local function visibility() open.Parent.Visible=not gui:GetAttribute("InMenu") and not gui:GetAttribute("Bonding") and not gui:GetAttribute("Talking") end
 for _,key in {"InMenu","Bonding","Talking"} do gui:GetAttributeChangedSignal(key):Connect(visibility) end
end
return Sky
