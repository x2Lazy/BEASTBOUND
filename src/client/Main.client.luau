local P=game:GetService('Players').LocalPlayer
local RS=game:GetService('ReplicatedStorage');local Run=game:GetService('RunService');local Input=game:GetService('UserInputService')
local remote=RS:WaitForChild('BeastboundCommand');local shared=RS:WaitForChild('BeastboundShared');local C=require(shared.Config);local Rig=require(shared.PreviewRig)
local gui=Instance.new('ScreenGui');gui.Name='BeastboundHUD';gui.ResetOnSpawn=false;gui.Parent=P:WaitForChild('PlayerGui')
local state,bond,selected,chosen,slot=nil,nil,nil,nil,1
local function send(a,b) remote:FireServer(a,b) end
local function style(o,color) o.BackgroundColor3=color or Color3.fromRGB(26,37,54);local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,9);c.Parent=o;local st=Instance.new('UIStroke');st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;st.Color=Color3.fromRGB(12,18,29);st.Thickness=3;st.Parent=o end
local function frame(parent,size,pos,color) local f=Instance.new('Frame');f.Size=size;f.Position=pos;style(f,color);f.Parent=parent;return f end
local function label(parent,t,size,pos) local l=Instance.new('TextLabel');l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=t;l.TextColor3=Color3.new(1,1,1);l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.TextWrapped=true;l.Parent=parent;return l end
local function button(parent,t,size,pos,fn,color) local b=Instance.new('TextButton');b.Size=size;b.Position=pos;b.Text=t;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextScaled=true;b.TextWrapped=true;Instance.new('UITextSizeConstraint',b).MaxTextSize=18;style(b,color or Color3.fromRGB(61,91,135));b.Parent=parent;b.Activated:Connect(fn);return b end
local function active() return state and state.creatures[state.active] end
local function slots() local g=active();return g and (g.slots or {'Bolt','Burst','Mend','Rush'}) or {} end
-- Companion HUD. Keep every displayed stat tied to the latest server snapshot.
local ink=Color3.fromRGB(15,24,39)
local gold=Color3.fromRGB(243,199,118)
local frost=Color3.fromRGB(182,209,225)
local hud=frame(gui,UDim2.fromOffset(316,118),UDim2.fromOffset(14,12),ink)
hud.Name='Companion'
local function edge(o,color)
 local stroke=o:FindFirstChildOfClass('UIStroke')
 stroke.Thickness=1
 stroke.Color=color
end
edge(hud,gold)
local function caption(parent,t,x,y,w,h,size,color)
 local l=label(parent,t,UDim2.fromOffset(w,h),UDim2.fromOffset(x,y))
 l.TextScaled=false
 l.TextSize=size
 l.TextColor3=color
 l.TextXAlignment=Enum.TextXAlignment.Left
 return l
end
local crest=frame(hud,UDim2.fromOffset(28,28),UDim2.fromOffset(21,15),ink)
crest.Rotation=45
edge(crest,gold)
local letter=caption(hud,'B',15,9,40,40,21,gold)
letter.TextXAlignment=Enum.TextXAlignment.Center
local title=caption(hud,'BEASTBOUND',66,6,240,25,18,Color3.new(1,1,1))
local sub=caption(hud,'COMPANION JOURNAL',66,30,240,16,11,gold)
local hint=caption(hud,'Find a wild beast nearby.\nPress B to start bonding.',18,54,286,52,14,frost)
local function meter(name,y,color)
 local rail=frame(hud,UDim2.fromOffset(280,22),UDim2.fromOffset(18,y),Color3.fromRGB(33,46,64))
 rail.Name=name
 edge(rail,Color3.fromRGB(60,79,99))
 rail.Visible=false
 local fill=Instance.new('Frame')
 fill.Name='Fill'
 fill.BackgroundColor3=color
 fill.BorderSizePixel=0
 fill.Parent=rail
 Instance.new('UICorner',fill).CornerRadius=UDim.new(0,8)
 local gradient=Instance.new('UIGradient',fill)
 gradient.Color=ColorSequence.new(Color3.fromRGB(155,175,185),Color3.new(1,1,1))
 local value=caption(rail,'',10,0,260,22,12,Color3.new(1,1,1))
 value.TextStrokeTransparency=.5
 return function(show,current,maximum)
  rail.Visible=show
  if not show then return end
  fill.Size=UDim2.fromScale(math.clamp(current/math.max(1,maximum),0,1),1)
  value.Text=string.format('%s    %d / %d',name,current,maximum)
 end
end
local health=meter('HEALTH',55,Color3.fromRGB(40,165,121))
local stamina=meter('ENERGY',83,Color3.fromRGB(47,135,214))
local function updateHud(s,g)
 local live=g~=nil and s.summoned==true
 local accent=g and C.Colors[g.element] or gold
 edge(crest,accent)
 letter.TextColor3=accent
 letter.Text=g and g.species:sub(1,1) or 'B'
 title.Text=g and (g.species..'   /   Lv. '..g.level) or 'BEASTBOUND'
 sub.Text=g and string.upper(g.element..'   •   '..(live and s.mode or 'Dismissed')) or 'FIRST COMPANION'
 hint.Text=g and 'Press T to summon your companion.' or 'Approach a beginner beast.\nPress B to tame, then time each hit.'
 hint.Visible=not live
 health(live,s.hp,s.maxhp)
 stamina(live,s.energy,100)
end
local notice=label(gui,'',UDim2.new(.8,0,0,25),UDim2.new(.1,0,0,138))
notice.TextStrokeTransparency=.25
local messageId=0
local function notify(message)
 messageId+=1
 local id=messageId
 notice.Text=message
 task.delay(4,function() if id==messageId then notice.Text='' end end)
end
local bar=frame(gui,UDim2.new(.86,0,0,112),UDim2.new(.5,0,1,-12),ink)
bar.AnchorPoint=Vector2.new(.5,1)
edge(bar,gold)
local limit=Instance.new('UISizeConstraint',bar)
limit.MaxSize=Vector2.new(840,112)
local buttons={}
-- Paths on a 24-unit canvas keep the ability glyphs usable without asset downloads.
local paths={
 Bolt={{15,2,5,14,12,14,9,22,20,10,13,10,15,2}},
 Burst={{12,1,15,9,23,12,15,15,12,23,9,15,1,12,9,9,12,1}},
 Mend={{9,3,15,3,15,9,21,9,21,15,15,15,15,21,9,21,9,15,3,15,3,9,9,9,9,3}},
 Rush={{4,4,12,12,4,20},{13,4,21,12,13,20}},
 shield={{12,2,21,6,19,16,12,22,5,16,3,6,12,2}},
 strike={{4,17,17,4,21,3,20,7,7,20},{3,12,12,21}},
 bleed={{12,2,20,14,18,19,12,22,6,19,4,14,12,2}},
 weaken={{4,7,12,15,20,7},{4,14,12,22,20,14}},
 slow={{5,3,19,3,5,21,19,21,5,3}},
 burn={{12,2,20,12,20,18,12,22,5,18,4,10,10,13,12,2}},
 hybrid={{2,12,9,4,16,12,9,20,2,12},{8,12,15,4,22,12,15,20,8,12}},
 double={{2,18,14,4},{10,20,22,6}},
 execute={{4,4,20,20},{4,20,20,4}},
 retreat={{11,4,3,12,11,20},{20,4,12,12,20,20}},
 expose={{1,12,12,4,23,12,12,20,1,12},{12,10,12,14}},
}
local aliases={area='Burst',dash='Rush',heal='Mend',energy='Bolt',haste='Rush',
 reflect='shield',cleanse='Burst',drain='bleed'}
local function drawIcon(parent,kind,color)
 parent:ClearAllChildren()
 for _,path in ipairs(paths[aliases[kind] or kind] or paths.strike) do
  for j=1,#path-2,2 do
   local start=Vector2.new(path[j],path[j+1])
   local delta=Vector2.new(path[j+2],path[j+3])-start
   local mid=start+delta*.5
   local line=Instance.new('Frame')
   line.AnchorPoint=Vector2.new(.5,.5)
   line.Position=UDim2.fromOffset(mid.X,mid.Y)
   line.Size=UDim2.fromOffset(delta.Magnitude+1,2)
   line.Rotation=math.deg(math.atan2(delta.Y,delta.X))
   line.BackgroundColor3=color
   line.BorderSizePixel=0
   line.Parent=parent
  end
 end
end
local function slotText(parent,y,h,cap)
 local l=label(parent,'',UDim2.new(1,-46,0,h),UDim2.fromOffset(40,y))
 l.TextXAlignment=Enum.TextXAlignment.Left
 Instance.new('UITextSizeConstraint',l).MaxTextSize=cap
 return l
end
for i=1,4 do
 local b=button(bar,'',UDim2.new(.25,-8,0,54),UDim2.new((i-1)*.25,4,0,5),function()
  local id=slots()[i]
  if id then send('Power',id) end
 end,ink)
 edge(b,frost)
 local icon=Instance.new('Frame',b)
 icon.BackgroundTransparency=1
 icon.Size=UDim2.fromOffset(24,24)
 icon.Position=UDim2.fromOffset(9,13)
 local fill=Instance.new('Frame',b)
 fill.BorderSizePixel=0
 fill.Position=UDim2.new(0,6,1,-5)
 local item={box=b,icon=icon,fill=fill,title=slotText(b,3,23,16),status=slotText(b,26,18,13)}
 buttons[i]=item
 local function fit()
  local compact=b.AbsoluteSize.X<115
  icon.Visible=not compact
  for _,l in ipairs({item.title,item.status}) do
   l.Position=UDim2.fromOffset(compact and 4 or 40,l.Position.Y.Offset)
   l.Size=UDim2.new(1,compact and -8 or -46,0,l.Size.Y.Offset)
   l.TextXAlignment=compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
  end
 end
 b:GetPropertyChangedSignal('AbsoluteSize'):Connect(fit)
 fit()
end
local function updateSlots(now)
 local g=active()
 local equipped=slots()
 for i,item in ipairs(buttons) do
  local id=equipped[i]
  local a=id and (C.Nodes[id] or C.Powers[id])
  local accent=g and C.Colors[g.element] or frost
  if item.id~=id or item.accent~=accent then
   item.id=id
   item.accent=accent
   item.title.Text=i..'  '..(a and (a.name or id) or 'Locked')
   drawIcon(item.icon,a and (a.kind or id) or 'shield',a and accent or frost)
  end
  local timeLeft=a and math.max(0,(state.cd[id] or 0)-now) or 0
  local status=not a and 'Tame first' or not state.summoned and 'Dismissed' or
   timeLeft>0 and 'Cooling' or state.energy<a.cost and 'Low energy' or 'Ready'
  if item.phase~=status or item.tint~=accent or item.power~=id then
   item.phase=status
   item.tint=accent
   item.power=id
   local ready=status=='Ready'
   local color=ready and accent or status=='Cooling' and gold or frost
   item.status.TextColor3=color
   item.status.Text=ready and (a.cost..' energy') or status
   item.box.BackgroundColor3=ready and ink:Lerp(accent,.22) or ink
   edge(item.box,ready and accent or ink:Lerp(color,.36))
   item.fill.BackgroundColor3=color
   item.fill.Visible=ready or status=='Cooling'
   item.fill.Size=UDim2.new(1,-12,0,3)
  end
  if status=='Cooling' then
   local progress=math.clamp(1-timeLeft/a.cd,0,1)
   item.fill.Size=UDim2.new(progress,-12*progress,0,3)
   item.status.Text=string.format('%.1f s',math.ceil(timeLeft*10)/10)
  end
 end
end
local commands={{'T Summon','Summon'},{'E Attack','Attack'},{'F Follow','Follow'},{'G Defend','Defend'},{'X Retreat','Retreat'},{'B Tame','Tame'}}
for i,a in ipairs(commands) do button(bar,a[1],UDim2.new(.158,0,0,40),UDim2.new((i-1)/6+.004,0,0,65),function() send(a[2],a[2]=='Attack' and selected or nil) end) end
local panel=frame(gui,UDim2.new(.88,0,.72,0),UDim2.new(.06,0,.13,0));panel.Visible=false
local content=Instance.new('Frame');content.BackgroundTransparency=1;content.Size=UDim2.new(1,-20,1,-60);content.Position=UDim2.fromOffset(10,50);content.Parent=panel
local mode='Inventory';local rebuild
button(panel,'Creatures',UDim2.new(.34,-10,0,36),UDim2.fromOffset(8,7),function() mode='Inventory';rebuild() end)
button(panel,'Power tree',UDim2.new(.34,-10,0,36),UDim2.new(.34,6,0,7),function() mode='Tree';rebuild() end)
button(panel,'Close',UDim2.new(.23,-8,0,36),UDim2.new(.77,0,0,7),function() panel.Visible=false end)
local branches={'Offense','Defense','Mobility','Elemental','Utility','Evolution'}
local colors={Color3.fromRGB(184,65,57),Color3.fromRGB(55,112,185),Color3.fromRGB(174,133,43),Color3.fromRGB(135,74,190),Color3.fromRGB(46,142,92),Color3.fromRGB(193,99,45)}
local zoom=1
local lastTree
local pan=Vector2.zero
local inspected,preview,roster
local rosterY=0
local function field(parent,text,x,y,w,h,color,maxSize)
 local l=label(parent,text,UDim2.fromScale(w,h),UDim2.fromScale(x,y))
 l.TextColor3=color
 local cap=Instance.new('UITextSizeConstraint',l)
 cap.MaxTextSize=maxSize
 return l
end

local function drawJournal()
 local index=inspected or state.active
 local g=state.creatures[index]
 if not g then index=state.active;g=active() end
 local accent=C.Colors[g.element]
 local isActive=index==state.active
 field(content,string.format('ROSTER   %02d / 12',#state.creatures),0,0,.31,.08,gold,14)
 roster=Instance.new('ScrollingFrame')
 roster.Name='Roster'
 roster.BackgroundTransparency=1
 roster.BorderSizePixel=0
 roster.ScrollBarThickness=4
 roster.ScrollBarImageColor3=gold
 roster.Size=UDim2.fromScale(.32,.9)
 roster.Position=UDim2.fromScale(0,.1)
 roster.CanvasSize=UDim2.fromOffset(0,#state.creatures*78+6)
 roster.Parent=content
 for i,v in ipairs(state.creatures) do
  local tint=C.Colors[v.element]
  local card=button(roster,'',UDim2.new(1,-14,0,68),UDim2.fromOffset(4,4+(i-1)*78),function()
   inspected=i
   rebuild()
  end,i==index and ink:Lerp(tint,.24) or ink)
  edge(card,i==index and gold or ink:Lerp(tint,.38))
  field(card,v.species..'   Lv. '..v.level,.04,.09,.92,.36,Color3.new(1,1,1),17)
  field(card,(i==state.active and 'ACTIVE   •   ' or '')..v.element,.04,.53,.92,.31,tint,13)
 end
 roster.CanvasPosition=Vector2.new(0,rosterY)
 local page=frame(content,UDim2.fromScale(.66,.99),UDim2.fromScale(.34,0),ink)
 edge(page,accent:Lerp(ink,.4))
 local wash=Instance.new('UIGradient',page)
 wash.Rotation=90
 page.BackgroundColor3=Color3.new(1,1,1)
 wash.Color=ColorSequence.new(ink:Lerp(accent,.23),ink)
 field(page,g.species..'   /   Lv. '..g.level,.02,.015,.96,.083,gold,24)
 field(page,g.element..'   +   '..g.secondary..'     •     '..g.trait,.03,.105,.94,.055,frost,15)
 local vp=Instance.new('ViewportFrame')
 vp.Name='Portrait'
 vp.BackgroundTransparency=1
 vp.Size=UDim2.fromScale(.96,.39)
 vp.Position=UDim2.fromScale(.02,.16)
 vp.Ambient=Color3.fromRGB(175,186,205)
 vp.LightColor=Color3.fromRGB(255,236,205)
 vp.LightDirection=Vector3.new(-1,-1,1)
 vp.Parent=page
 local rig=Rig.new(g.species,accent,g.seed)
 rig.model.Parent=vp
 Rig.pose(rig,Vector3.zero,0,false,false,0)
 local cam=Instance.new('Camera',vp)
 cam.FieldOfView=32
 vp.CurrentCamera=cam
 local function focus()
  local aspect=vp.AbsoluteSize.X/math.max(1,vp.AbsoluteSize.Y)
  local distance=math.max(11.6,15/math.max(.5,aspect))
  local center=Vector3.new(0,2.05,0)*rig.scale
  cam.CFrame=CFrame.lookAt(center+Vector3.new(.82,.24,-.65).Unit*distance*rig.scale,center)
 end
 vp:GetPropertyChangedSignal('AbsoluteSize'):Connect(focus)
 focus()
 preview={rig=rig,age=0,elapsed=0,speed=({Bear=1.7,Wolf=2.25,Fox=3})[g.species]}
 local needed=g.level*50
 field(page,string.format('%d / %d XP',g.xp,needed),.05,.55,.9,.055,frost,14)
 local track=frame(page,UDim2.fromScale(.84,.016),UDim2.fromScale(.08,.62),ink)
 edge(track,ink)
 local fill=Instance.new('Frame',track)
 fill.Name='Progress'
 fill.BorderSizePixel=0
 fill.Size=UDim2.fromScale(math.clamp(g.xp/needed,0,1),1)
 fill.BackgroundColor3=accent
 Instance.new('UICorner',fill)
 preview.mastery=g.mastery or 0
 preview.info=field(page,string.format('%d skill points     •     %d mastery',g.points,g.mastery or 0),.03,.66,.94,.062,gold,16)
 field(page,'Genetic seed   '..g.seed,.04,.74,.92,.048,frost,12)
 local action=button(page,'',UDim2.fromScale(.86,.128),UDim2.fromScale(.07,.835),function()
  if isActive then mode='Tree';rebuild()
  elseif state.summoned then panel.Visible=false;notify('Dismiss your companion before switching.')
  elseif workspace:GetServerTimeNow()>=(state.lockUntil or 0) then send('Select',index) end
 end,ink:Lerp(accent,.3))
 edge(action,accent)
 local cap=action:FindFirstChildOfClass('UITextSizeConstraint')
 cap.MaxTextSize=17
 action.Text=isActive and 'View powers' or state.summoned and 'Close to dismiss companion' or
  workspace:GetServerTimeNow()<(state.lockUntil or 0) and 'Combat locked' or 'Set active'
end

-- Only animate the inspected rig. Keep paws planted and pivot around joints.
local function animateJournal(dt)
 if not preview or not panel.Visible or mode~='Inventory' then return end
 local p=preview
 p.elapsed+=dt
 if p.elapsed<1/30 then return end
 p.age+=p.elapsed
 p.elapsed=0
 local r=p.rig
 local t=p.age*p.speed
 local breath=CFrame.new(0,.048*math.sin(t)*r.scale,0)
 local neck=CFrame.new(Vector3.new(0,2.6,-1.36)*r.scale)
 local base=CFrame.new(Vector3.new(0,2.2,1.95)*r.scale)
 local head=breath*neck*CFrame.Angles(.045*math.sin(t),.17*math.sin(t*.55),0)*neck:Inverse()
 local tail=breath*base*CFrame.Angles(.06*math.cos(t),.27*math.sin(t*1.4),0)*base:Inverse()
 for _,part in ipairs(r.parts) do
  if not part.g or part.g=='head' or part.g=='tail' then
   local transform=part.g=='head' and head or part.g=='tail' and tail or breath
   part.p.CFrame=transform*part.cf
  end
 end
end
rebuild=function()
 preview=nil
 if roster then rosterY=roster.CanvasPosition.Y;roster=nil end
 if lastTree then pan=lastTree.CanvasPosition;lastTree=nil end
 content:ClearAllChildren();local g=active();if not g then label(content,'Your journal is empty. Tame a creature first!',UDim2.fromScale(1,1),UDim2.new());return end
 if mode=='Inventory' then
 drawJournal()
 else
 local scroll=Instance.new('ScrollingFrame')
 lastTree=scroll
 scroll.Size=UDim2.new(.72,0,1,-42)
 scroll.Position=UDim2.fromOffset(0,42)
 scroll.BackgroundTransparency=1
 scroll.ScrollBarThickness=7
 scroll.CanvasSize=UDim2.fromOffset(640*zoom,6*390*zoom)
 scroll.Parent=content
 local canvas=Instance.new('Frame')
 canvas.Size=UDim2.fromOffset(640,2340)
 canvas.BackgroundTransparency=1
 canvas.Parent=scroll
 Instance.new('UIScale',canvas).Scale=zoom
 scroll.CanvasPosition=pan
 local function resize(delta)
  local nextZoom=math.clamp(zoom+delta,.5,1.5)
  local center=scroll.AbsoluteWindowSize*.5
  local nextPan=(scroll.CanvasPosition+center)*(nextZoom/zoom)-center
  zoom=nextZoom
  lastTree=nil
  pan=Vector2.new(math.max(0,nextPan.X),math.max(0,nextPan.Y))
  rebuild()
 end
 button(content,'−',UDim2.fromOffset(32,30),UDim2.fromOffset(2,3),function() resize(-.25) end)
 label(content,math.round(zoom*100)..'%',UDim2.fromOffset(52,24),UDim2.fromOffset(37,6))
 button(content,'+',UDim2.fromOffset(32,30),UDim2.fromOffset(92,3),function() resize(.25) end)
 -- Rows follow the binary prerequisites in Config, with one column per depth.
 local rows={2.75,1.5,4,1,2.5,3.5,4.5,.5,1.5,2.5}
 local depths={0,1,1,2,2,2,2,3,3,3}
 local positions={}
 for bi,branch in ipairs(branches) do
  local top=(bi-1)*390
  caption(canvas,string.upper(branch),12,top+4,160,24,15,gold)
  for j=1,10 do
   local id=branch..j
   local n=C.Nodes[id]
   local point=Vector2.new(74+depths[j]*160,top+32+rows[j]*70)
   positions[id]=point
   if n.requires then
    local prev=positions[n.requires]
    local link=Instance.new('Frame')
    link.AnchorPoint=Vector2.new(.5,.5)
    link.Position=UDim2.fromOffset((point.X+prev.X)/2,(point.Y+prev.Y)/2)
    link.Size=UDim2.fromOffset((point-prev).Magnitude,3)
    link.Rotation=math.deg(math.atan2(point.Y-prev.Y,point.X-prev.X))
    link.BorderSizePixel=0
    link.BackgroundColor3=g.nodes[n.requires] and gold or Color3.fromRGB(77,94,118)
    link.Parent=canvas
   end
  end
 end
 for bi,branch in ipairs(branches) do
  for j=1,10 do
   local id=branch..j
   local n=C.Nodes[id]
   local point=positions[id]
   local available=not n.requires or g.nodes[n.requires]
   local tint=g.nodes[id] and colors[bi] or available and colors[bi]:Lerp(ink,.45) or ink
   local node=button(canvas,n.name,UDim2.fromOffset(120,48),UDim2.fromOffset(point.X-60,point.Y-24),
    function() chosen=id;rebuild() end,tint)
   node.TextScaled=false
   node.TextSize=14
   node.TextColor3=available and Color3.new(1,1,1) or frost
   edge(node,chosen==id and gold or colors[bi])
   if chosen==id then node:FindFirstChildOfClass('UIStroke').Thickness=3 end
  end
 end
 local n=chosen and C.Nodes[chosen];label(content,'SKILL POINTS: '..g.points..'\n'..(n and (n.name..'\n'..n.kind..'\nEnergy '..n.cost..' | '..n.cd..'s\nRequires '..(n.requires and C.Nodes[n.requires].name or 'None')) or 'Select a power'),UDim2.fromScale(.26,.48),UDim2.fromScale(.74,0));if n then button(content,g.nodes[chosen] and 'Unlocked' or 'Learn · 1 SP',UDim2.fromScale(.25,.12),UDim2.fromScale(.74,.5),function() send('Skill',chosen) end);for i=1,4 do button(content,'Equip '..i,UDim2.fromScale(.12,.12),UDim2.fromScale(.74+(i-1)%2*.13,.65+math.floor((i-1)/2)*.14),function() send('Equip',{slot=i,id=chosen}) end) end end
 end
end
local function toggle(m) if bond then return end;panel.Visible=not panel.Visible or mode~=m;mode=m; if panel.Visible then rebuild() end end
button(gui,'I Journal',UDim2.fromOffset(95,36),UDim2.new(1,-210,0,15),function() toggle('Inventory') end);button(gui,'K Powers',UDim2.fromOffset(95,36),UDim2.new(1,-105,0,15),function() toggle('Tree') end)
local scale=Instance.new('UIScale',hud)
local function layout()
 local size=gui.AbsoluteSize
 scale.Scale=math.clamp(math.min((size.X-24)/316,size.Y/420),.65,1)
 local narrow=size.X<565
 for _,obj in gui:GetChildren() do
  if obj:IsA('TextButton') then
   local journal=obj.Text=='I Journal'
   obj.Position=UDim2.new(1,journal and -210 or -105,0,narrow and math.ceil(118*scale.Scale)+20 or 15)
  end
 end
 notice.Position=UDim2.new(.1,0,0,math.ceil(118*scale.Scale)+(narrow and 60 or 18))
end
gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
layout()
panel:GetPropertyChangedSignal('Visible'):Connect(function()
 if not panel.Visible then inspected=nil;preview=nil end
 hud.Visible=not panel.Visible
 bar.Visible=not panel.Visible
 notice.Visible=not panel.Visible
end)
local challenge=frame(gui,UDim2.new(.55,0,0,170),UDim2.new(.225,0,.32,0));challenge.Visible=false;local bondText=label(challenge,'',UDim2.new(1,0,0,55),UDim2.new());local track=frame(challenge,UDim2.new(.9,0,0,22),UDim2.new(.05,0,0,65));local zone=frame(track,UDim2.fromScale(.3,1),UDim2.new(),Color3.fromRGB(68,190,100));local marker=frame(track,UDim2.new(0,5,1,8),UDim2.new(),Color3.new(1,1,1));button(challenge,'BOND · SPACE',UDim2.new(.7,0,0,50),UDim2.new(.15,0,0,105),function() send('BondHit') end)
local signature='';remote.OnClientEvent:Connect(function(kind,s) if kind=='Bond' then panel.Visible=false;bond=s;challenge.Visible=true;zone.Size=UDim2.fromScale(s.width*2,1);zone.Position=UDim2.fromScale(s.center-s.width,0);bondText.Text='Trust '..s.trust..' / '..(s.difficulty+2)..'  |  Stress '..s.stress..' / 3';return elseif kind=='BondEnd' then bond=nil;challenge.Visible=false;notify(s);return elseif kind~='State' then return end;if state and state.active~=s.active then inspected=nil end;state=s;local g=active();updateHud(s,g);if s.message then notify(s.message) end;local sig=g and (tostring(s.active)..':'..#s.creatures..':'..g.points..':'..g.level..':'..g.xp..':'..tostring(s.summoned)..':'..tostring((s.lockUntil or 0)>workspace:GetServerTimeNow())..':'..table.concat(slots(),',')) or 'empty';if sig~=signature then signature=sig;if panel.Visible then rebuild() end elseif preview and g and (not inspected or inspected==s.active) and preview.mastery~=(g.mastery or 0) then preview.mastery=g.mastery or 0;preview.info.Text=string.format('%d skill points     •     %d mastery',g.points,preview.mastery) end end)
local mouse=P:GetMouse();mouse.Button1Down:Connect(function() local m=mouse.Target and mouse.Target:FindFirstAncestorOfClass('Model');if m and m:GetAttribute('WildIndex') then selected=m:GetAttribute('WildIndex');notify('Target: '..m.Name) end end)
Input.InputBegan:Connect(function(i,processed) if processed then return end;local k=i.KeyCode.Name;if bond and k=='Space' then send('BondHit');return end;if k=='I' then toggle('Inventory');return elseif k=='K' then toggle('Tree');return end;local map={T=1,E=2,F=3,G=4,X=5,B=6};if map[k] then local a=commands[map[k]];send(a[2],a[2]=='Attack' and selected or nil) end;local index=({One=1,Two=2,Three=3,Four=4})[k];if index and slots()[index] then send('Power',slots()[index]) end end)
Run.RenderStepped:Connect(function(dt) animateJournal(dt or 0);local now=workspace:GetServerTimeNow();if bond then local phase=(math.max(0,now-bond.start)*(.65+bond.difficulty*.16))%2;marker.Position=UDim2.fromScale(1-math.abs(phase-1),0) end;updateSlots(now) end)
send('Sync');task.delay(3,function() send('Sync') end)
