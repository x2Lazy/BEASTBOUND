local RS=game:GetService("ReplicatedStorage")
local A=require(RS:WaitForChild("BeastboundShared"):WaitForChild("Atlas"))
local F=require(RS.BeastboundShared:WaitForChild("Filigree"))
local remote=RS:WaitForChild("BeastboundCommand")
local player=game.Players.LocalPlayer
local hud=player:WaitForChild("PlayerGui"):WaitForChild("BeastboundHUD")
local input=game:GetService("UserInputService")
local screen=Instance.new("ScreenGui",hud.Parent)
screen.Name="VerdantAtlas"
screen.ResetOnSpawn=false
screen.DisplayOrder=4
local function syncVisibility() screen.Enabled=not hud:GetAttribute("Welcome") end
hud:GetAttributeChangedSignal("Welcome"):Connect(syncVisibility)
syncVisibility()
local V,U,D=Vector2.new,UDim2.fromScale,UDim2.fromOffset
local ink,cream,gold,sea=Color3.fromHex("0B1024"),Color3.fromHex("FFF4DA"),Color3.fromHex("F4CD86"),Color3.fromHex("70E8BD")
local function box(parent,name,pos,size,color,kind)
 local f=Instance.new(kind or "Frame")
 f.Name=name;f.BackgroundColor3=color;f.BorderSizePixel=0;f.Position=pos;f.Size=size;f.Parent=parent
 if f:IsA("TextButton") then f.Text="" end
 return f
end
local function rim(f,c,r)
 local stroke=Instance.new("UIStroke",f);stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 stroke.Color=c;stroke.Thickness=1.2
 if f:IsA("TextButton") then require(game.ReplicatedStorage.BeastboundShared.Filigree).bevel(f,stroke) end
 Instance.new("UICorner",f).CornerRadius=UDim.new(0,r or 7)
end
local function label(parent,name,pos,size,c,max)
 local l=box(parent,name,pos,size,ink,"TextLabel")
 l.BackgroundTransparency=1;l.Text=name;l.TextColor3=c;l.TextScaled=true;l.TextWrapped=true
 l.Font=Enum.Font.BuilderSansBold
 Instance.new("UITextSizeConstraint",l).MaxTextSize=max
 return l
end
local function action(parent,name,pos,size,c,callback)
 local b=box(parent,name,pos,size,c,"TextButton")
 rim(b,c:Lerp(cream,.22));F.bevel(b,b:FindFirstChildOfClass("UIStroke"))
 label(b,name,U(.05,.08),U(.9,.84),cream,15)
 b.Activated:Connect(callback)
 return b
end
local mini=box(screen,"Minimap",UDim2.new(1,-14,0,65),D(172,194),ink,"TextButton")
mini.AnchorPoint=V(1,0);rim(mini,gold)
F.trim(mini);F.wash(mini)
local miniScale=Instance.new("UIScale",mini)
local miniTitle=label(mini,"Oakheart",U(.02,.824),U(.96,.085),cream,13)
local miniSub=label(mini,"M   /   WORLD MAP",U(.02,.917),U(.96,.06),gold,10)
local overlay=box(screen,"Overlay",U(0,0),U(1,1),ink,"TextButton")
overlay.BackgroundTransparency=.25;overlay.Visible=false
local panel=box(overlay,"Map",U(.5,.5),U(.94,.91),ink)
panel.AnchorPoint=V(.5,.5);panel.Active=true;rim(panel,gold,14)
Instance.new("UIAspectRatioConstraint",panel).AspectRatio=1.54
Instance.new("UISizeConstraint",panel).MaxSize=V(980,640)
F.trim(panel);F.wash(panel)
local map=box(panel,"Chart",U(.018,.028),U(.61,.94),ink,"TextButton")
local radar=box(mini,"Local",D(6,6),D(160,150),ink)
map.ClipsDescendants=true;radar.ClipsDescendants=true
require(script.Parent.Artwork).add(panel,"Map",U(.644,.058),U(.06,.084))
local function coords(x,z) return U(.5+x/3200,.5+z/4000) end
local function xy(v) return V(.5+v.x/3200,.5+v.z/4000) end
local function dot(parent,name,pos,n,c)
 local o=box(parent,name,pos,D(n,n),c)
 o.AnchorPoint=V(.5,.5);o.Rotation=45
 return o
end
local function chart(host,multiple)
 local f=box(host,"Landscape",U(0,0),U(multiple,multiple),Color3.fromHex("345951"),"ImageLabel")
 f.ImageTransparency=0
 return f
end
local main=chart(map,1)
local localMap=chart(radar,10)
localMap.Size=U(10,12.5)
-- A vector field guide works even when editable images are disabled.
local function paint(host)
 local layer=box(host,"Relief",U(0,0),U(1,1),Color3.fromHex("203c38"))
 local function patch(x,z,w,h,c)
  local shape=box(layer,"Land",coords(x,z),U(w/3200,h/4000),Color3.fromHex(c))
  shape.AnchorPoint=V(.5,.5)
  return shape
 end
 local function ellipse(x,z,w,h,c)
  local o=patch(x,z,w,h,c)
  Instance.new("UICorner",o).CornerRadius=UDim.new(1,0)
 end
 local function stroke(x,z,xx,zz,width,c)
  local dx,dz=xx-x,zz-z
  local l=patch((x+xx)*.5,(z+zz)*.5,math.sqrt(dx*dx+dz*dz)+width*.45,width,c)
  l.Rotation=math.deg(math.atan2(dz,dx))
 end
 local land={"735229","1D483B","174856","354C69","634637","765533","512E45"}
 local tint={"967742","386550","29726D","596E82","795F45","8B693C","77474A"}
 patch(-310,-473,980,654,land[3]);patch(-310,17,980,326,land[2]);patch(-310,490,980,620,land[5])
 patch(490,-467.5,620,665,land[4]);patch(490,42.5,620,355,land[6]);patch(490,510,620,580,land[7])
 for i=8,19 do
  local v=A.routes[i]
  ellipse(v.lakeX,v.z,304,304,"CDB47C")
  ellipse(v.lakeX,v.z,264,264,"2DA6AE")
  ellipse(v.lakeX,v.z,211,211,"12597C")

  patch(v.x+math.sign(v.x)*54,v.z,108,12,"CFB579")
 end
 for side,path in A.roads do
  for i=1,491,10 do stroke(side*path[i],i*8-2008,side*path[i+10],i*8-1928,12,"CFB579") end
 end
 local rng=Random.new(411)
 for j=1,54 do
  local x,z=rng:NextNumber(-730,730),rng:NextNumber(-735,735)
  local id=A.region(x,z)
  local h,water=A.sample(x,z)
  if water>12 and h>5 then
   local w=math.clamp(65+h*2,64,190)
   local shape=patch(x,z,w,w*.65,tint[id])
   shape.BackgroundTransparency=.4;shape.Rotation=math.noise(x/110,z/110)*66
   Instance.new("UICorner",shape).CornerRadius=UDim.new(.46,0)
  end
 end
 for i=1,7 do
  patch(-800+200*i,0,1.8,1600,"EFE8B5").BackgroundTransparency=.89
  patch(0,-800+200*i,1600,1.8,"EFE8B5").BackgroundTransparency=.89
 end
 for j=1,63 do
  local x,z=rng:NextInteger(-730,730),rng:NextInteger(-730,730)
  local id=A.region(x,z)
  if id==4 then
   local peak=label(layer,"▲",coords(x,z),U(.056,.054),Color3.fromHex("9EB4C3"),32)
   peak.AnchorPoint=V(.5,.5);peak.TextTransparency=.25
  elseif id==5 or id==6 or id==7 then
   local tile=label(layer,id==5 and "III" or id==6 and "~" or "◆",coords(x,z),U(.038,.03),Color3.fromHex(id==7 and "E59692" or "EAB777"),18)
   tile.AnchorPoint=V(.5,.5);tile.TextTransparency=.49
  elseif id==2 or id==3 then
   for a=-1,1 do
    local symbol=label(layer,"♠",coords(x+a*24,z+math.abs(a)*18),U(.027,.026),Color3.fromHex("91D1A7"),17)
    symbol.AnchorPoint=V(.5,.5);symbol.TextTransparency=.33
   end
  end
 end
 ellipse(0,0,220,220,land[1])
 ellipse(0,0,174,174,tint[1])
 for _,road in {{-600,-770,-600,0},{0,-770,0,770},{-770,0,770,0},{0,-300,520,-300},{0,400,520,400}} do
  stroke(road[1],road[2],road[3],road[4],6,"BDA77D")
 end
 for _,w in {43,32} do
  local col=w==43 and "6BBEBB" or "21567C"
  for z=-800,775,25 do stroke(A.river(z),z,A.river(z+25),z+25,w,col) end
  for x=-800,-175,25 do stroke(x,A.brook(x),x+25,A.brook(x+25),w*.62,col) end
  ellipse(-137,-375,134+w,134+w,col)
  ellipse(254,209,114+w,114+w,col)
 end
 patch(-600,A.brook(-600),11,75,"E1B974")
 for _,z in A.bridges do
  patch(A.river(z),z,92,17,"543B2E")
  patch(A.river(z),z,92,9,"E1B974")
 end
 for i,c in ipairs(A.camps) do
  local center=A.zones[i]
  for j=1,5 do
   local t=j/6
   local x,z=c.x+(center.x-c.x)*t,c.z+(center.z-c.z)*t
   ellipse(x,z,6,6,"FFDA97")
  end
 end
 for _,c in A.caves do
  local mark=label(layer,"?",coords(c[1],c[2]),U(.039,.039),gold,16)
  mark.AnchorPoint=V(.5,.5);mark.TextStrokeTransparency=.4
 end
end
paint(main)
paint(localMap)
task.defer(function()
 local draw=require(script.Parent:WaitForChild("Relief"))
 draw(main)
 require(script.Parent.Cartography).paint(main,localMap)
end)
local camps,actors={},{}
local objective
local markers={}
local ways,relics={},{}
local selected=1
local waypoint
local title=label(panel,"THE WILDS",U(.706,.075),U(.262,.05),gold,15)
local subtitle=label(panel,"",U(.65,.125),U(.33,.094),cream,26)
local range=label(panel,"",U(.65,.228),U(.33,.045),sea,14)
local hint=label(panel,"",U(.66,.275),U(.31,.049),cream,14)
local status=label(panel,"",U(.65,.545),U(.33,.073),gold,13)
local counter=label(panel,"",U(.65,.9),U(.33,.05),gold,12)
local lines,keys={},{}
for i,key in ipairs({"FIELD CAMP","HERD","PACK","AFTER DARK"}) do
 local yy=.337+(i-1)*.05
 local l=label(panel,key,U(.659,yy),U(.12,.04),Color3.fromHex("A6C5CA"),11)
 keys[i]=l
 l.TextXAlignment=Enum.TextXAlignment.Left
 local v=label(panel,"",U(.78,yy),U(.184,.04),cream,13)
 v.TextXAlignment=Enum.TextXAlignment.Right;lines[i]=v
end
local seals={}
local passport={}
for i=1,7 do
 local site=A.archives[i]
 local stamp=dot(panel,"Stamp",U(.68+(i-1)*.045,.969),8,sea)
 passport[i]=stamp
 dot(localMap,"Gate",coords(site[1],site[2]),7,gold)
end
for _,x in ipairs({-16,16}) do dot(localMap,"Exchange",coords(x,-32),6,gold) end
local book=require(game.ReplicatedStorage.BeastboundShared.Bestiary)
local function show(id)
 local headings=id>7 and {"WATER","SKY","SHORE","FIELD GUIDE"} or {"FIELD CAMP","HERD","PACK","AFTER DARK"}
 for i,l in ipairs(keys) do l.Text=headings[i] end
 if id>7 then
  selected=id
  local v=A.routes[id]
  local start=(id-2)*10
  subtitle.Text=v.name
  range.Text="LEVELS   "..v.level
  hint.Text=ways[tostring(id)] and "Beacon attuned. Travel when out of combat." or "Follow the gold trail to attune this beacon."
  lines[1].Text=book.list[start+4].name
  lines[2].Text=book.list[start+7].name
  lines[3].Text=book.list[start+10].name
  lines[4].Text="#"..(start+1).." – "..(start+10)
  status.Text="4 swimmers   /   3 flyers   /   3 shore"
  counter.Text="LAKE   "..(id-7).." / 12     •     NORTH ↑"
  for i,b in ipairs(markers) do b.BackgroundColor3=i==id and gold or (i==1 or ways[tostring(i)]) and sea or ink end
  return
 end
 local site=A.camps[id]
 lines[1].Text=site.name;lines[2].Text=site.family;lines[3].Text=site.hunter
 lines[4].Text=({[2]="Moonlit Owl",[3]="Moonlit Mothwing",[7]="Moonlit Raven"})[id] or "Camp shelter"
 selected=id
 local zone=A.zones[id]
 subtitle.Text=zone.name
 range.Text=id==1 and "SANCTUARY" or id==7 and "ARENA" or "LEVELS  "..zone.level
 hint.Text=id==1 and "Return to the market and the village gates." or
  (ways[tostring(id)] and "Waystone attuned. Travel when out of combat." or "Visit the beacon to unlock this route.")
 status.Text=A.landmarks[id].."    /    "..(seals[tostring(id)] and "STAMPED" or "OPEN CONTRACT")
 local n=0;for _ in pairs(relics) do n+=1 end
 counter.Text=n.." / 3  RELICS     •     NORTH ↑"
 for i,b in ipairs(markers) do
  b.BackgroundColor3=i==id and gold or (i==1 or ways[tostring(i)]) and sea or ink
 end
end
local perf=action(panel,"Effects   /   Full",U(.67,.85),U(.29,.045),Color3.fromHex("184D56"),function()
 player:SetAttribute("ReducedFX",not player:GetAttribute("ReducedFX"))
end)
local text=perf:FindFirstChildOfClass("TextLabel")
player:GetAttributeChangedSignal("ReducedFX"):Connect(function()
 text.Text=player:GetAttribute("ReducedFX") and "Effects   /   Light" or "Effects   /   Full"
end)
local legend=label(panel,"◆  CAMP     •     ●  RANGER",U(.65,.025),U(.28,.037),sea,12)
local function toggle(open)
 if hud:GetAttribute("Welcome") or hud:GetAttribute("Pack") or hud:GetAttribute("Talking") or hud:GetAttribute("Bonding") then return end
 overlay.Visible=open
 hud:SetAttribute("MapOpen",open)
 hud.Enabled=not open
 if open then show(selected) end
end
hud:GetAttributeChangedSignal("GuideRoute"):Connect(function()
 local id=hud:GetAttribute("GuideRoute")
 if id and A.routes[id] then selected=id;toggle(true);hud:SetAttribute("GuideRoute",nil) end
end)
for i,v in ipairs(A.routes) do
 local pos=coords(v.x,v.z)
 local b=box(main,v.name,pos,D(17,17),ink,"TextButton")
 b.AnchorPoint=V(.5,.5);b.Rotation=45;rim(b,cream,3)
 markers[i]=b
 local name=label(main,i<=7 and "" or v.short,pos+UDim2.new(0,0,0,-13),U(.22,.048),cream,14)
 name.AnchorPoint=V(.5,1);name.TextStrokeTransparency=.14;name.ZIndex=5
 b.Activated:Connect(function() show(i) end)
 dot(localMap,v.short,pos,8,gold)
end
local you=dot(main,"Player",U(.5,.5),10,Color3.new(1,1,1))
local arrow=label(radar,"▲",U(.4,.4),U(.2,.2),cream,21)
arrow.TextStrokeTransparency=.1
local pin=dot(main,"Pin",U(.5,.5),10,Color3.fromHex("ff7656"))
local pointer=dot(radar,"Destination",U(.5,.5),9,Color3.fromHex("ff7656"))
local function mark(point)
 waypoint=point
 pin.Visible=point~=nil;pointer.Visible=point~=nil
 if point then pin.Position=coords(point.X,point.Y) end
end
mark(nil)
for i,c in ipairs(A.camps) do
 local b=box(main,c.name,coords(c.x,c.z),D(12,12),Color3.fromHex(c.tint),"TextButton")
 b.AnchorPoint=V(.5,.5);b.Rotation=45;b.ZIndex=3;rim(b,cream,2)
 camps[i]=b
 dot(localMap,c.name,coords(c.x,c.z),10,Color3.fromHex(c.tint))
 b.Activated:Connect(function()
  show(i);mark(V(c.x,c.z));subtitle.Text=c.name
  hint.Text=c.family.." herd   /   "..c.hunter.." pack\nSpring, forage and supplies"
  status.Text="Camp pinned   •   Travel uses the waystone"
 end)
end
local taskPin=label(main,"!",U(.5,.5),D(25,28),gold,23)
taskPin.ZIndex=6;taskPin.AnchorPoint=V(.5,1);taskPin.TextStrokeTransparency=.05;taskPin.Visible=false
local taskDot=dot(radar,"Task",U(.5,.5),10,gold);taskDot.Visible=false;taskDot.ZIndex=4
for i,offset in ipairs(A.offsets) do
 local z=A.zones[i]
 local pos=coords(z.x+offset[1],z.z+offset[2])
 local glyph=label(localMap,"▲",pos,D(19,19),gold,16)
 glyph.AnchorPoint=V(.5,.5)
 local title=label(localMap,A.landmarks[i],pos+UDim2.fromOffset(0,7),D(89,14),cream,10)
 title.AnchorPoint=V(.5,0);title.TextStrokeTransparency=.18
end
local function observe(m)
 if not m:GetAttribute("Ranger") then return end
 local button=box(main,m.Name,U(.5,.5),D(8,8),sea,"TextButton")
 button.AnchorPoint=V(.5,.5);button.ZIndex=4;rim(button,ink,6)
 local marker=dot(localMap,m.Name,U(.5,.5),7,sea)
 Instance.new("UICorner",marker).CornerRadius=UDim.new(1,0)
 actors[m]={button,marker}
 button.Activated:Connect(function()
  if not m.PrimaryPart then return end
  local pos=m.PrimaryPart.Position
  show(m:GetAttribute("Camp") or 1);subtitle.Text=m.Name
  hint.Text=(m:GetAttribute("Personality") or "Ranger").."   /   "..(m:GetAttribute("Mood") or "Exploring")
  mark(V(pos.X,pos.Z));status.Text="Last position pinned"
 end)
end
task.spawn(function()
 local world=workspace:WaitForChild("BeastboundRuntime")
 world.ChildAdded:Connect(observe)
 for _,m in world:GetChildren() do observe(m) end
end)
map.Activated:Connect(function(io)
 if not io then return end
 local uv=(V(io.Position.X,io.Position.Y)-map.AbsolutePosition)/map.AbsoluteSize
 for i,v in ipairs(A.routes) do
  if (xy(v)-uv).Magnitude<.041 or (v.lakeX and (V(.5+v.lakeX/3200,.5+v.z/4000)-uv).Magnitude<.041) then show(i);return end
 end
 mark((uv-V(.5,.5))*V(3200,4000))
 status.Text="Custom pin placed"
end)
action(panel,"Travel",U(.66,.64),U(.31,.09),Color3.fromHex("505CB2"),function()
 if selected~=1 and not ways[tostring(selected)] then status.Text="Discover this waystone first";return end
 remote:FireServer("Travel",selected)
end)
action(panel,"Pin site",U(.66,.755),U(.145,.084),Color3.fromHex("3C4772"),function()
 local v=A.camps[selected] or A.routes[selected];mark(V(v.x,v.z));status.Text=v.name.." pinned"
end)
action(panel,"Goal",U(.817,.755),U(.085,.084),Color3.fromHex("815537"),function()
 if selected>7 then local v=A.routes[selected];mark(V(v.lakeX,v.z));status.Text="Lake center pinned";return end
 local site=A.archives[selected];mark(V(site[1],site[2]));status.Text="Hold R beneath the arch to stamp"
end)
action(panel,"×",U(.91,.755),U(.06,.084),ink,function() mark(nil);status.Text="" end)
action(panel,"×",U(.932,.012),U(.05,.058),ink,function() toggle(false) end)
mini.Activated:Connect(function() toggle(true) end)
input.InputBegan:Connect(function(io,used)
 if not used and io.KeyCode==Enum.KeyCode.M then toggle(not overlay.Visible) end
end)
remote.OnClientEvent:Connect(function(kind,data)
 if kind=="State" then
  seals=data.seals or {}
  for i,v in ipairs(passport) do v.BackgroundColor3=seals[tostring(i)] and sea or Color3.fromHex("425966") end
  return
 end
 if kind=="FieldTask" then objective=data;return end
 if kind=="Atlas" then ways=data.ways;relics=data.relics;show(selected)
 elseif kind=="ShowMap" then selected=data;toggle(true)
 elseif kind=="Trip" then if data==true then mark(nil);toggle(false) else status.Text=data end
 elseif kind=="Market" or kind=="Bond" or kind=="Ranger" or kind=="Practice" then overlay.Visible=false;hud.Enabled=true;hud:SetAttribute("MapOpen",false) end
end)
local elapsed=0
game:GetService("RunService").RenderStepped:Connect(function(dt)
 elapsed+=dt;if elapsed<.08 then return end;elapsed=0
 mini.Visible=not overlay.Visible and not hud:GetAttribute("InMenu") and not hud:GetAttribute("Bonding")
 local cam=workspace.CurrentCamera
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not cam or not root then return end
 local width=cam.ViewportSize.X
 miniScale.Scale=width<440 and .41 or math.clamp(math.min(width/1080,cam.ViewportSize.Y/650),.53,1)
 mini.Position=UDim2.new(1,-12,0,width<705 and 69 or 62)
 local pos=V(root.Position.X,root.Position.Z)
 local goal
 if objective then
  local camp=A.camps[objective.region]
  goal=V(camp.x-7,camp.z-7)
 end
 for m,pair in pairs(actors) do
  if not m.Parent then pair[1]:Destroy();pair[2]:Destroy();actors[m]=nil
  elseif m.PrimaryPart then
   local here=m.PrimaryPart.Position
   -- A hidden atlas does not need to invalidate its entire canvas per ranger.
   local onMap=overlay.Visible
   local localView=mini.Visible and math.abs(here.X-pos.X)<180 and math.abs(here.Z-pos.Y)<180
   pair[2].Visible=localView
   if onMap or localView then
    local point=coords(here.X,here.Z)
    if onMap then pair[1].Position=point end
    if localView then pair[2].Position=point end
   end
   if objective and objective.ready and objective.id==m:GetAttribute("Ranger") then goal=V(here.X,here.Z) end
  end
 end
 taskPin.Visible=goal~=nil;taskDot.Visible=goal~=nil
 if goal then
  taskPin.Position=coords(goal.X,goal.Y)
  local delta=goal-pos
  local offset=delta/math.max(320,math.max(math.abs(delta.X),math.abs(delta.Y))/.45)
  taskDot.Position=U(.5+offset.X,.5+offset.Y)
 end
 localMap.Position=U(-4.5-pos.X/320,-5.75-pos.Y/320)
 you.Position=coords(pos.X,pos.Y)
 arrow.Rotation=math.deg(math.atan2(cam.CFrame.LookVector.X,-cam.CFrame.LookVector.Z))
 local v=A.zones[A.region(pos.X,pos.Y)]
 for i=8,19 do local lake=A.routes[i];if (pos-V(lake.lakeX,lake.z)).Magnitude<295 then v=lake;break end end
 miniTitle.Text=v.name
 miniSub.Text="M  /  "..(workspace:GetAttribute("Weather") or "WORLD MAP")
 if waypoint then
  local delta=waypoint-pos
  local offset=delta/math.max(320,math.max(math.abs(delta.X),math.abs(delta.Y))/.45)
  pointer.Position=U(.5+offset.X,.5+offset.Y)
  miniSub.Text="PIN    "..math.floor(delta.Magnitude).." STUDS"
 end
end)
task.delay(1.4,function() remote:FireServer("Sync") end)
