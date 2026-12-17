local P=game:GetService('Players').LocalPlayer
local RS=game:GetService('ReplicatedStorage');local Run=game:GetService('RunService');local Input=game:GetService('UserInputService')
local remote=RS:WaitForChild('BeastboundCommand');local shared=RS:WaitForChild('BeastboundShared');local C=require(shared.Config);local Rig=require(shared.PreviewRig)
local F=require(shared:WaitForChild("Filigree"))
local Paths=require(shared.Paths)
local Art=require(script.Parent.Artwork)
local gui=Instance.new('ScreenGui');gui.Name='BeastboundHUD';gui.ResetOnSpawn=false;gui.Parent=P:WaitForChild('PlayerGui')
local Sky=require(script.Parent.Skytrail)
Sky.start(gui,remote)
local state,bond,selected,chosen,slot=nil,nil,nil,nil,1
local function send(a,b)
 if a=="Summon" and workspace.CurrentCamera then
  local look=workspace.CurrentCamera.CFrame.LookVector
  if look.X^2+look.Z^2>.01 then b=math.atan2(-look.X,-look.Z) end
 end
 remote:FireServer(a,b)
end
local function style(o,color) o.BackgroundColor3=color or Color3.fromHex("1B2441");local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,8);c.Parent=o;local st=Instance.new('UIStroke');st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;st.Color=Color3.fromRGB(12,18,29);st.Thickness=1;st.Color=Color3.fromRGB(73,99,120);st.Parent=o
 F.bevel(o,st)
end
local function frame(parent,size,pos,color) local f=Instance.new('Frame');f.Size=size;f.Position=pos;style(f,color);f.Parent=parent;return f end
local function label(parent,t,size,pos) local l=Instance.new('TextLabel');l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=t;l.TextColor3=Color3.new(1,1,1);l.Font=Enum.Font.BuilderSansBold;l.TextScaled=true;l.TextWrapped=true;l.Parent=parent;return l end
local function button(parent,t,size,pos,fn,color) local b=Instance.new('TextButton');b.Size=size;b.Position=pos;b.Text=t;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.BuilderSansBold;b.TextStrokeColor3=Color3.fromHex('08262E');b.TextStrokeTransparency=.87;b.TextScaled=true;b.TextWrapped=true;Instance.new('UITextSizeConstraint',b).MaxTextSize=15;style(b,color or Color3.fromHex("333F68"));b.Parent=parent;b.Activated:Connect(fn);return b end
local function active() return state and state.creatures[state.active] end
local function slots() local g=active();return g and (g.slots or {'Bolt','Burst','Mend','Rush'}) or {} end
-- Companion HUD. Keep every displayed stat tied to the latest server snapshot.
local ink=Color3.fromHex("0B1024")
local gold=Color3.fromHex("FFD692")
local frost=Color3.fromHex("CCD8ED")
local hud=frame(gui,UDim2.fromOffset(316,174),UDim2.fromOffset(14,12),ink)
F.trim(hud)
hud.Name='Companion'
local function edge(o,color)
 local stroke=o:FindFirstChildOfClass('UIStroke')
 stroke.Thickness=1
 stroke.Color=color
end
local card=Color3.fromHex("1B2441")
local sea=Color3.fromHex("67EAC3")
local rim=Color3.fromHex("777FB5")
hud.BackgroundColor3=card
edge(hud,rim)
local function caption(parent,t,x,y,w,h,size,color)
 local l=label(parent,t,UDim2.fromOffset(w,h),UDim2.fromOffset(x,y))
 l.TextScaled=false
 l.TextSize=size
 l.TextColor3=color
 l.TextXAlignment=Enum.TextXAlignment.Left
 return l
end
local tag=caption(hud,"COMPANION    /    01",17,8,282,17,11,frost)
local crest=frame(hud,UDim2.fromOffset(28,28),UDim2.fromOffset(268,36),ink)
crest.Rotation=45
edge(crest,gold)
local letter=caption(hud,'B',262,30,40,40,21,gold)
letter.TextXAlignment=Enum.TextXAlignment.Center
local title=caption(hud,'BEASTBOUND',17,25,230,28,21,Color3.fromHex('FFF4DA'))
local sub=caption(hud,'COMPANION JOURNAL',18,54,240,16,11,gold)
local hint=caption(hud,'Find a wild beast nearby.\nPress B to start bonding.',18,74,286,42,14,frost)
local function meter(name,y,color)
 local rail=frame(hud,UDim2.fromOffset(280,6),UDim2.fromOffset(18,y+16),rim)
 edge(rail,rim)
 local fill=Instance.new('Frame',rail);fill.BorderSizePixel=0;fill.BackgroundColor3=color
 Instance.new('UICorner',fill)
 F.wash(fill)
 for i=1,3 do F.line(rail,UDim2.fromScale(i/4,.5),UDim2.fromOffset(2,6),ink,.4) end
 local key=caption(hud,name,38,y,126,13,10,frost)
 local icon=Art.add(hud,name=="VITALITY" and "Heart" or name=="ENERGY" and "Bolt" or "Ice",UDim2.fromOffset(16,y-3),UDim2.fromOffset(17,17))
 local value=caption(hud,'',142,y,156,13,11,color)
 value.TextXAlignment=Enum.TextXAlignment.Right
 local last,tween
 return function(show,current,maximum)
  if icon then icon.Visible=show end
  rail.Visible=show;key.Visible=show;value.Visible=show
  if not show then return end
  local ratio=math.clamp(current/math.max(1,maximum),0,1)
  if ratio~=last then
   if tween then tween:Cancel() end
   if last then
    tween=game:GetService('TweenService'):Create(fill,TweenInfo.new(.19,Enum.EasingStyle.Quad),{Size=UDim2.fromScale(ratio,1)})
    tween:Play()
   else fill.Size=UDim2.fromScale(ratio,1) end
   last=ratio
  end
  value.Text=name=='RESONANCE' and math.floor(current)..'%' or math.floor(current)..' / '..maximum
 end
end
local health=meter('VITALITY',76,sea)
local stamina=meter('ENERGY',107,Color3.fromHex('66C4F4'))
local resonance=meter('RESONANCE',138,gold)
local portrait=Instance.new("ViewportFrame",hud)
portrait.Size=UDim2.fromOffset(58,58);portrait.Position=UDim2.fromOffset(252,12)
portrait.BackgroundTransparency=1;portrait.Ambient=frost;portrait.LightColor=Color3.new(1,1,1)
portrait.LightDirection=Vector3.new(-1,-1,1)
local lastPortrait
local drawSquad,cycleOrder=require(script.Parent.Squad)(hud,send)
local function updateHud(s,g)
 drawSquad(s)
 local token=g and (g.species..tostring(g.seed)..tostring(g.stage)..tostring(g.charm))
 if lastPortrait~=token then
  lastPortrait=token;portrait:ClearAllChildren()
  letter.Visible=g==nil;crest.Visible=g==nil
  if g then
   local art=Rig.new(g.species,C.Colors[g.element],g.seed,g)
   Rig.pose(art,Vector3.zero,0,false,false,0);art.model.Parent=portrait
   local camera=Instance.new("Camera",portrait);camera.FieldOfView=34;portrait.CurrentCamera=camera
   local head=Vector3.new(0,2.65,-1.56)*art.scale
   camera.CFrame=CFrame.lookAt(head+Vector3.new(3.7,1.7,-6.95)*art.scale,head)
  end
 end
 local live=g~=nil and s.summoned==true
 local accent=g and C.Colors[g.element] or gold
 hud.Size=UDim2.fromOffset(316,live and 174 or 123)
 tag.Text=g and string.format('COMPANION    /    %02d',s.active) or 'BEASTBOUND     /     EXPEDITION'
 tag.Text..="     /     "..(s.crowns or 0).." CR"
 edge(crest,accent)
 letter.TextColor3=accent
 letter.Text=g and g.species:sub(1,1) or 'B'
 title.Text=g and (C.Bestiary.title(g)..'   /   Lv. '..g.level) or 'BEASTBOUND'
 sub.Text=g and string.upper(g.element..'   •   '..(live and s.mode or 'Dismissed')) or 'FIRST COMPANION'
 hint.Text=g and 'Press T to summon your companion.' or 'Approach a beginner beast.\nPress B to tame, then repeat the calls.'
 if live and s.opponent then
  local mult=C.matchup(g.element,s.opponent)
  sub.Text=string.upper(g.element..'   /   '..s.opponent)..(mult>1 and '   +25%' or mult<1 and '   −20%' or '   EVEN')
  sub.TextColor3=mult>1 and sea or mult<1 and Color3.fromHex("FF896C") or gold
 else sub.TextColor3=gold end
 hint.Visible=not live
 resonance(live,s.resonance or 0,100)
 health(live,s.hp,s.maxhp)
 stamina(live,s.energy,100)
end
local notice=label(gui,'',UDim2.new(.48,0,0,25),UDim2.new(.1,0,0,138))
notice.TextStrokeTransparency=.25
local messageId=0
local function notify(message)
 messageId+=1
 local id=messageId
 notice.Text=(gui.AbsoluteSize.X>=1050 and string.match(message,"^Formation summoned")) and "" or message
 task.delay(4,function() if id==messageId then notice.Text='' end end)
end
local bar=frame(gui,UDim2.new(.86,0,0,112),UDim2.new(.5,0,1,-12),ink)
bar.AnchorPoint=Vector2.new(.5,1)
edge(bar,gold)
F.trim(bar,gold)
local limit=Instance.new('UISizeConstraint',bar)
limit.MaxSize=Vector2.new(840,112)
local reactions=frame(bar,UDim2.new(1,0,0,41),UDim2.fromOffset(0,-47),ink)
edge(reactions,rim)
local reactionKeys={}
local reactionButtons={}
for i,name in ipairs({'Dodge','Guard','Counter','Ultimate'}) do
 local spec=C.Reactions[name]
 reactionKeys[spec.key]=name
 local b=button(reactions,'',UDim2.new(.25,-7,1,-8),UDim2.new((i-1)*.25,4,0,4),function() send('React',name) end,card)
 b.Name=name;edge(b,rim);reactionButtons[name]=b
end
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
 local art=({Bolt="Bolt",Rush="Rush",Mend="Heart",Burst="Ice",heal="Leaf",dash="Rush",haste="Bolt",energy="Bolt",cleanse="Leaf"})[kind]
 if art and Art.add(parent,art,UDim2.fromScale(-.12,-.12),UDim2.fromScale(1.24,1.24)) then return end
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
 reactions.Visible=state~=nil and state.summoned
 if reactions.Visible then
  for name,b in pairs(reactionButtons) do
   local spec=C.Reactions[name]
   local left=math.max(0,(state.cd[name] or 0)-now)
   local ready=left<=0 and state.energy>=spec.cost and (name~="Ultimate" or (state.resonance or 0)>=100)
   b.BackgroundColor3=ready and (name=="Ultimate" and gold or card) or ink
   b.TextColor3=ready and (name=="Ultimate" and ink or sea) or frost
   b.Text=spec.key.."   "..(left>0 and string.format("%.1fs",left) or name)
  end
 end
 local equipped=slots()
 for i,item in ipairs(buttons) do
  local id=equipped[i]
  local a=id and (Paths.node(g,id) or C.Powers[id])
  local accent=g and C.Colors[g.element] or frost
  if item.id~=id or item.accent~=accent or item.seed~=(g and g.seed) then
   item.seed=g and g.seed
   item.id=id
   item.accent=accent
   item.title.Text=i..'  '..(a and (a.name or id) or 'Locked')
   drawIcon(item.icon,a and (a.kind or id) or 'shield',a and gold or frost)
  end
  local timeLeft=a and math.max(0,(state.cd[id] or 0)-now) or 0
  local status=not a and 'Tame first' or not state.summoned and 'Dismissed' or
   timeLeft>0 and 'Cooling' or state.energy<a.cost and 'Low energy' or 'Ready'
  if item.phase~=status or item.tint~=accent or item.power~=id then
   item.phase=status
   item.tint=accent
   item.power=id
   local ready=status=='Ready'
   local color=ready and gold or status=='Cooling' and gold or frost
   item.status.TextColor3=ready and Color3.new(1,1,1) or color
   item.status.Text=ready and (a.cost..' energy') or status
   item.box.BackgroundColor3=ready and Color3.fromHex(({"215C7B","983E41","15674F","624788"})[i]) or ink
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
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromScale(.93,.88)
Instance.new('UISizeConstraint',panel).MaxSize=Vector2.new(1030,665)
edge(panel,gold)
panel.BackgroundColor3=ink;F.trim(panel);F.trim(bar,sea);F.trim(reactions,sea)
local panelScale=Instance.new('UIScale',panel)
local content=Instance.new('Frame');content.BackgroundTransparency=1;content.Size=UDim2.new(1,-20,1,-60);content.Position=UDim2.fromOffset(10,50);content.Parent=panel
local mode='Inventory';local rebuild
local journalTab=button(panel,'Creatures',UDim2.new(.26,-10,0,36),UDim2.fromOffset(8,7),function() mode='Inventory';rebuild() end)
local treeTab=button(panel,'Power tree',UDim2.new(.26,-10,0,36),UDim2.new(.26,6,0,7),function() mode='Tree';rebuild() end)
button(panel,'Close',UDim2.new(.23,-8,0,36),UDim2.new(.77,0,0,7),function() panel.Visible=false end)
local guideTab=button(panel,'Field guide',UDim2.new(.25,-10,0,36),UDim2.new(.52,4,0,7),function() mode='Guide';rebuild() end)
local branches={'Offense','Defense','Mobility','Elemental','Utility','Evolution'}
local colors={Color3.fromRGB(184,65,57),Color3.fromRGB(55,112,185),Color3.fromRGB(174,133,43),Color3.fromRGB(135,74,190),Color3.fromRGB(46,142,92),Color3.fromRGB(193,99,45)}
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
 local party=state.party or {}
 field(content,string.format('FORMATION   %d / 5',1+#party),0,0,.31,.08,gold,14)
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
   chosen=nil;inspected=i
   rebuild()
  end,i==index and ink:Lerp(tint,.24) or ink)
  F.line(card,UDim2.fromScale(.04,.5),UDim2.new(0,3,.58,0),tint,.05)
  edge(card,i==index and gold or ink:Lerp(tint,.38))
  field(card,v.species..'   Lv. '..v.level,.04,.09,.92,.36,Color3.new(1,1,1),17)
  field(card,(i==state.active and 'LEAD   •   ' or table.find(party,i) and 'ALLY   •   ' or '')..v.element..'   /   '..v.genes.rarity,.04,.53,.92,.31,tint,13)
 end
 roster.CanvasPosition=Vector2.new(0,rosterY)
 local page=frame(content,UDim2.fromScale(.66,.99),UDim2.fromScale(.34,0),ink)
 edge(page,accent:Lerp(ink,.4))
 local wash=F.wash(page);F.trim(page,accent)
 wash.Rotation=90
 page.BackgroundColor3=Color3.new(1,1,1)
 wash.Color=ColorSequence.new(ink:Lerp(accent,.23),ink)
 field(page,C.Bestiary.title(g)..'   /   Lv. '..g.level,.02,.015,.96,.083,gold,24)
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
 local rig=Rig.new(g.species,accent,g.seed,g)
 rig.model.Parent=vp
 Rig.pose(rig,Vector3.zero,0,false,false,0)
 local cam=Instance.new('Camera',vp)
 cam.FieldOfView=32
 vp.CurrentCamera=cam
 local function focus()
  local aspect=vp.AbsoluteSize.X/math.max(1,vp.AbsoluteSize.Y)
  local distance=math.max(13.3,16/math.max(.5,aspect))
  local center=Vector3.new(0,2.36,0)*rig.scale
  if rig.model:GetAttribute("Form")=="serpent" then center+=Vector3.zAxis*6*rig.scale;distance*=2.5 end
  cam.CFrame=CFrame.lookAt(center+Vector3.new(.82,.24,-.65).Unit*distance*rig.scale,center)
 end
 Sky.inspect(vp,rig,cam)
 vp:GetPropertyChangedSignal('AbsoluteSize'):Connect(focus)
 focus()
 preview={rig=rig,age=0,elapsed=0,speed=({Bear=1.7,Wolf=2.25,Fox=3})[C.Species[g.species].style]}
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
 preview.info=field(page,string.format('%d SP  •  %d mastery',g.points,g.mastery or 0),.02,.66,.47,.062,gold,15)
 button(page,'Train  •  '..(state.training or 0)..' pts',UDim2.fromScale(.45,.08),UDim2.fromScale(.51,.651),function()
  inspected=index;mode='Train';rebuild()
 end,ink:Lerp(accent,.45))
 field(page,(g.moonlit and 'Moonlit  •  ' or '')..g.genes.rarity..(g.genes.mutation and '  •  Mutant' or '')..'   /   '..math.round(g.genes.size*100)..'% size    •    Seed '..g.seed,.04,.74,.92,.048,frost,12)
 local inParty=table.find(party,index)
 local action=button(page,isActive and 'View powers' or 'Set lead',UDim2.fromScale(isActive and .38 or .26,.128),UDim2.fromScale(.025,.835),function()
  if isActive then mode='Tree';rebuild()
  elseif state.summoned then notify('Recall your formation with T first.')
  elseif workspace:GetServerTimeNow()>=(state.lockUntil or 0) then send('Select',index)
  else notify('Still recovering') end
 end,ink:Lerp(accent,.3))
 edge(action,accent)
 if not isActive then
  button(page,'Powers',UDim2.fromScale(.24,.128),UDim2.fromScale(.31,.835),function()
   inspected=index;chosen=nil;mode='Tree';rebuild()
  end,ink:Lerp(accent,.4))
 end
 local text=state.summoned and 'Recall all' or isActive and 'Summon  •  '..(1+#party) or inParty and 'Remove ally' or #party==4 and 'Party full' or 'Add ally'
 local join=button(page,text,UDim2.fromScale(.405,.128),UDim2.fromScale(.57,.835),function()
  if state.summoned or isActive then send('Summon')
  elseif not inParty and #party==4 then notify('Remove an ally first.')
  else send('Party',index) end
 end,ink:Lerp(gold,.22))
 edge(join,gold)

end

-- Only animate the inspected rig. Keep paws planted and pivot around joints.
local function animateJournal(dt)
 if not preview or not panel.Visible then return end
 local p=preview
 p.elapsed+=dt
 if p.elapsed<1/30 then return end
 p.age+=p.elapsed
 p.elapsed=0
 local r=p.rig
 if p.cam then
  local angle=.72+math.sin(p.age*.59)*.57
  local center=Vector3.yAxis*2.3*r.scale
  local serpent=r.model:GetAttribute("Form")=="serpent"
  if serpent then center+=Vector3.zAxis*6*r.scale;angle=1.27+.2*math.sin(p.age) end
  p.cam.CFrame=CFrame.lookAt(center+Vector3.new(math.sin(angle),.26,-math.cos(angle))*(serpent and 32 or 15)*r.scale,center)
 end
 local t=p.age*p.speed
 local breath=CFrame.new(0,.048*math.sin(t)*r.scale,0)
 local neck=CFrame.new(Vector3.new(0,2.6,-1.36)*r.scale)
 local base=CFrame.new(Vector3.new(0,2.2,1.95)*r.scale)
 local head=breath*neck*CFrame.Angles(.045*math.sin(t),.17*math.sin(t*.55),0)*neck:Inverse()
 local tail=breath*base*CFrame.Angles(.06*math.cos(t),.27*math.sin(t*1.4),0)*base:Inverse()
 for _,part in ipairs(r.parts) do
  if part.g and part.g:sub(1,4)=="coil" then
   local k=tonumber(part.g:sub(5))
   part.p.CFrame=CFrame.new(math.sin(t*1.6-k*.52)*.115*k*r.scale,0,0)*part.cf
  elseif part.g and part.g:sub(1,4)=="wing" then
   local side=tonumber(part.g:sub(5))
   local joint=CFrame.new(side*.8*r.scale,2.2*r.scale,0)
   part.p.CFrame=joint*CFrame.Angles(0,0,side*.29*math.sin(t*1.6))*joint:Inverse()*part.cf
  elseif part.g=='head'  or part.g=='jaw' or part.g=='ears' or part.g=='eyes' or part.g=='tail' then
   local transform=part.g=='tail' and tail or head
   part.p.CFrame=transform*part.cf
  end
 end
end
local zoom=.72
local focus=Vector2.new(940,940)
local effects={
  shield="Reduce incoming hits for 5s",heal="Restore health",cleanse="Clear harmful effects",
  energy="Restore 45 energy",haste="Move faster for 5s",reflect="Return damage for 5s",
  retreat="Disengage and gain speed",area="Hit nearby enemies",execute="Bonus below 25% HP",
  double="Amplified strike",drain="Recover health on hit",slow="Slow prey for 4s",
  weaken="Lower damage for 5s",expose="Boost incoming damage",burn="Burn over 4s",
  bleed="Bleed over 4s",dash="Strike and gain speed",hybrid="Combine both elements",strike="Direct damage"
 }
local function constellation(g)
 local view=frame(content,UDim2.new(.72,0,1,-45),UDim2.fromOffset(0,43),Color3.fromHex("080D21"))
 view.Name='Constellation'
 view.ClipsDescendants=true
 view.Active=true
 local canvas=Instance.new('Frame',view)
 canvas.Name='Sky'
 canvas.Size=UDim2.fromOffset(1880,1880)
 canvas.BackgroundTransparency=1
 local astral=require(script.Parent.Astral)
 astral.art(canvas,"disc",.5,.5,.79,.14)
 astral.art(canvas,"rim",.5,.5,.96,.18)
 local scale=Instance.new('UIScale',canvas)
 local center=Vector2.new(940,940)
 local function render()
  scale.Scale=zoom
  focus=Vector2.new(math.clamp(focus.X,0,1880),math.clamp(focus.Y,0,1880))
  canvas.Position=UDim2.new(.5,-focus.X*zoom,.5,-focus.Y*zoom)
 end
 local function chip(text,x,w,cb,color)
  local b=button(content,text,UDim2.fromOffset(w,32),UDim2.fromOffset(x,1),cb,color or ink)
  b:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize=13
  return b
 end
 local function fit() zoom=math.clamp(math.min(view.AbsoluteSize.X,view.AbsoluteSize.Y)/1860,.10,.72);focus=center;render() end
 local function resize(amount,offset)
  local before=zoom
  zoom=math.clamp(zoom*amount,.14,2)
  focus+=offset*(1/before-1/zoom)
  render()
 end
 chip('−',0,31,function() resize(.8,Vector2.zero) end)
 chip('+',36,31,function() resize(1.25,Vector2.zero) end)
 chip('Fit',72,40,fit)
 chip('Home',117,55,function() zoom=.72;focus=center;render() end)
 local function polar(i,d,a)
  local angle=(i-1)*math.pi/3-math.pi/2+a
  return center+Vector2.new(math.cos(angle),math.sin(angle))*d
 end
 local function ring(radius,color)
  local o=Instance.new('Frame',canvas)
  o.Size=UDim2.fromOffset(radius*2,radius*2)
  o.Position=UDim2.fromOffset(940-radius,940-radius)
  o.BackgroundTransparency=1
  Instance.new('UICorner',o).CornerRadius=UDim.new(1,0)
  local stroke=Instance.new('UIStroke',o);stroke.Color=color;stroke.Transparency=.48
 end
 local function line(a,b,color,width)
  local link=Instance.new('Frame',canvas)
  link.AnchorPoint=Vector2.one*.5
  link.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
  link.Size=UDim2.fromOffset((b-a).Magnitude,width)
  link.Rotation=math.deg(math.atan2(b.Y-a.Y,b.X-a.X))
  link.BackgroundColor3=color;link.BorderSizePixel=0
 end
 local rng=Random.new(405)
 for j=1,145 do
  local star=Instance.new('Frame',canvas)
  star.Size=UDim2.fromOffset(j%3+1,j%3+1)
  star.Position=UDim2.fromScale(rng:NextNumber(),rng:NextNumber())
  star.BorderSizePixel=0;star.BackgroundColor3=frost;star.BackgroundTransparency=rng:NextNumber(.45,.9)
 end
 for _,r in {92,164,319,482,640,785,884} do ring(r,Color3.fromRGB(57,86,109)) end
 local points={}
 local angles={0,-.25,.25,-.384,-.123,.123,.384,-.36,-.12,.12,.36,-.36,-.12,.12}
 local radii={164,319,319,482,482,482,482,640,640,640,640,785,785,785}
 for i,branch in ipairs(branches) do
  if content.AbsoluteSize.X>615 then
   local shortcut=button(content,branch:sub(1,3):upper(),UDim2.new(.12,-34,0,32),UDim2.new((i-1)*.12,178-(i-1)*30,0,1),function()
    focus=polar(i,460,0);zoom=math.clamp(math.min(view.AbsoluteSize.X,view.AbsoluteSize.Y)/625,.28,.92);render()
   end,colors[i]:Lerp(ink,.48))
   shortcut:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize=11
  end
  local tip=polar(i,875,0)
  local title=caption(canvas,string.upper(branch),tip.X-84,tip.Y-14,168,28,19,colors[i]:Lerp(Color3.new(1,1,1),.46))
  title.TextXAlignment=Enum.TextXAlignment.Center
  for j=1,14 do
   local id=branch..j
   local n=Paths.node(g,id)
   local pt=polar(i,radii[j],angles[j])
   points[id]=pt
   local prev=points[n.requires] or center
   local open=not n.requires or g.nodes[n.requires]
   local mid=(prev+pt)*.5
   local tone=chosen==id and gold or open and colors[i]:Lerp(frost,.35) or Color3.fromHex("455577")
   if open then line(prev,pt,tone:Lerp(ink,.7),7) end
   line(prev,pt,tone,open and 3 or 2)
   F.line(canvas,UDim2.fromOffset(mid.X,mid.Y),UDim2.fromOffset(8,8),tone,0,45)
  end
 end
 local core=frame(canvas,UDim2.fromOffset(136,136),UDim2.fromOffset(872,872),ink)
 core:FindFirstChildOfClass('UICorner').CornerRadius=UDim.new(1,0)
 edge(core,gold)
 field(core,g.species,.1,.24,.8,.29,gold,23)
 field(core,'LV '..g.level..'  /  '..g.points..' SP',.1,.55,.8,.15,frost,14)
 local drag
 local moved=false
 local function locate(io)
  return Vector2.new(io.Position.X,io.Position.Y)-view.AbsolutePosition
 end
 local function inside(v)
  return v.X>=0 and v.Y>=0 and v.X<=view.AbsoluteSize.X and v.Y<=view.AbsoluteSize.Y
 end
 local bindings={}
 local function listen(signal,fn) table.insert(bindings,signal:Connect(fn)) end
 listen(Input.InputBegan,function(io)
  if not gui.Enabled or not panel.Visible or not inside(locate(io)) then return end
  if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then
   moved=false;drag={input=io,at=locate(io),start=focus}
  end
 end)
 listen(Input.InputChanged,function(io)
  if not gui.Enabled or not panel.Visible then drag=nil;return end
  local point=locate(io)
  if io.UserInputType==Enum.UserInputType.MouseWheel and inside(point) then
   resize(1.18^io.Position.Z,point-view.AbsoluteSize*.5)
  elseif drag and (io==drag.input or io.UserInputType==Enum.UserInputType.MouseMovement) then
   local delta=point-drag.at
   if delta.Magnitude>4 then moved=true end
   if moved then focus=drag.start-delta/zoom;render() end
  end
 end)
 listen(Input.InputEnded,function(io)
  if drag and (io==drag.input or io.UserInputType==Enum.UserInputType.MouseButton1) then drag=nil end
 end)
 view.Destroying:Connect(function() for _,c in ipairs(bindings) do c:Disconnect() end end)
 for i,branch in ipairs(branches) do
  for j=1,14 do
   local id=branch..j
   local n=Paths.node(g,id)
   local pt=points[id]
   local known=g.nodes[id]
   local available=not n.requires or g.nodes[n.requires]
   local tint=known and colors[i]:Lerp(ink,.22) or available and colors[i]:Lerp(ink,.61) or ink
   local b=button(canvas,'',UDim2.fromOffset(66,66),UDim2.fromOffset(pt.X-33,pt.Y-33),function()
    if not moved then chosen=id;rebuild() end
   end,tint)
   b.Name=id
   b:FindFirstChildOfClass('UICorner').CornerRadius=UDim.new(1,0)
   if available or chosen==id then
    local wheel=astral.art(b,"rim",.5,.5,1.42,chosen==id and 1 or .62)
    if wheel and chosen==id and not P:GetAttribute("StillUI") then
     game:GetService("TweenService"):Create(wheel,TweenInfo.new(19,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=360}):Play()
    end
   end
   edge(b,chosen==id and gold or known and frost or colors[i])
   local glyph=Instance.new('Frame',b)
   glyph.BackgroundTransparency=1
   glyph.Position=UDim2.fromOffset(21,21)
   glyph.Size=UDim2.fromOffset(24,24)
   drawIcon(glyph,n.kind,available and gold or colors[i]:Lerp(frost,.38))
   local text=field(b,n.name,-.47,1.13,1.94,.46,available and Color3.new(1,1,1) or frost,16)
   text.TextStrokeTransparency=.25
   text.TextStrokeColor3=ink
   local assigned=table.find(g.slots or {},id)
   if assigned then field(b,tostring(assigned),.07,.04,.24,.25,gold,16) end
   if n.bonus then edge(b,known and sea or gold) end
   if known then field(b,'✓',.77,.04,.2,.2,gold,13) end
  end
 end
 render()
end
local region,index,confirm=2,1,nil
local Atlas=require(shared.Atlas)
local function guide()
 local B=C.Bestiary
 local owned,total={},0
 for _,v in ipairs(state and state.creatures or {}) do
  if not owned[v.species] then total+=1;owned[v.species]=true end
 end
 local function flip(dir)
  region=2+(region-2+dir)%18;index=(region-2)*10+1;confirm=nil;rebuild()
 end
 button(content,'‹',UDim2.fromScale(.066,.1),UDim2.fromScale(.01,.01),function() flip(-1) end)
 button(content,'›',UDim2.fromScale(.066,.1),UDim2.fromScale(.47,.01),function() flip(1) end)
 button(content,Atlas.routes[region].name.."   ↗",UDim2.fromScale(.376,.098),UDim2.fromScale(.085,.01),function()
  panel.Visible=false;preview=nil;gui:SetAttribute("GuideRoute",region)
 end,Color3.fromHex("215B65"))
 Art.add(content,"Journal",UDim2.fromScale(.585,.008),UDim2.fromScale(.057,.085))
 field(content,string.format('%02d / 180   BONDED',total),.65,.008,.33,.078,frost,16)
 for i=1,18 do
  local count=0
  for k=1,10 do if owned[B.list[(i-1)*10+k].name] then count+=1 end end
  local track=frame(content,UDim2.fromScale(.016,.009),UDim2.fromScale(.636+(i-1)*.019,.089),i==region-1 and frost or card)
  if count>0 then frame(track,UDim2.fromScale(count/10,1),UDim2.fromScale(0,0),gold) end
 end
 for i=1,10 do
  local id=(region-2)*10+i
  local def=B.list[id]
  local x,y=.01+(i-1)%2*.267,.15+math.floor((i-1)/2)*.121
  local tile=button(content,'',UDim2.fromScale(.253,.104),UDim2.fromScale(x,y),function() index=id;rebuild() end,index==id and Color3.fromHex("4259A6") or card:Lerp(def.coat,.22))
  local mark=owned[def.name] and "Crown" or ({"Leaf","Rush","Ice","Bolt"})[def.temper+1]
  if not require(script.Parent.Portraits)(tile,def) and not Art.add(tile,mark,UDim2.fromScale(.027,.14),UDim2.fromScale(.18,.72)) then
   F.line(tile,UDim2.fromScale(.1,.5),UDim2.fromOffset(8,8),owned[def.name] and gold or def.coat,0,45)
  end
  edge(tile,index==id and gold or def.coat)
  field(tile,string.format('%02d   %s',id,def.name),.21,.04,.76,.54,owned[def.name] and gold or Color3.new(1,1,1),16)
  field(tile,(def.medium and string.upper(def.medium)..'  /  ' or '')..(owned[def.name] and 'BONDED' or B.disposition(def)),.21,.59,.76,.31,frost,12)
 end
 local def=B.list[index]
 local research=state.research
 if research then
  local title=research.goal and (research.count.." / "..research.goal.."  •  +"..research.reward.." crowns") or "Research complete"
  field(content,title,.01,.766,.245,.048,gold,14)
  button(content,"Rations "..research.rations.." / 3   "..(research.enabled and "On" or "Off"),UDim2.fromScale(.247,.051),UDim2.fromScale(.28,.765),function()
   send("Rations",not research.enabled)
  end)
 end
 local stand=frame(content,UDim2.fromScale(.432,.425),UDim2.fromScale(.559,.12),ink:Lerp(def.coat,.21))
 F.trim(stand,def.coat);edge(stand,def.coat)
 for _,d in ipairs({.64,.8}) do
  local halo=Instance.new('Frame',stand);halo.AnchorPoint=Vector2.new(.5,.5)
  halo.Size=UDim2.fromScale(d,d);halo.Position=UDim2.fromScale(.5,.5);halo.BackgroundTransparency=1
  Instance.new("UIAspectRatioConstraint",halo)
  Instance.new("UICorner",halo).CornerRadius=UDim.new(1,0)
  local haloStroke=Instance.new("UIStroke",halo);haloStroke.Color=gold;haloStroke.Transparency=.75
 end
 require(script.Parent.Horizon)(stand,.34)
 local vp=Instance.new('ViewportFrame',content)
 vp.Size=UDim2.fromScale(.43,.435);vp.Position=UDim2.fromScale(.56,.11)
 vp.BackgroundTransparency=1;vp.Ambient=frost;vp.LightColor=Color3.new(1,1,1)
 local rig=Rig.new(def.name,gold,index*211)
 rig.model.Parent=vp;Rig.pose(rig,Vector3.zero,0,false,false,0)
 local cam=Instance.new('Camera',vp);vp.CurrentCamera=cam;cam.FieldOfView=32
 preview={rig=rig,age=0,elapsed=0,speed=2,cam=cam}
 field(content,def.name,.55,.555,.45,.076,gold,23)
 field(content,def.hp..' HP    •    '..def.speed..' speed    •    '..def.damage..' attack',.55,.64,.45,.06,frost,15)
 field(content,({'Peaceful unless provoked.','Shies away when approached.','Defends its territory within 10 studs.','Pursues nearby companions and rangers.'})[def.temper+1],.55,.7,.45,.09,frost,15)
 local g=active()
 if g and not g.path and g.level>=15 and not state.summoned then
  field(content,confirm and 'Choose '..confirm..' again to confirm. This is permanent.' or 'Evolve '..g.species..' permanently. Bonuses increase at 35 and 60.',.02,.83,.47,.14,gold,16)
  for j,path in ipairs({'Dawn','Dusk'}) do
   button(content,path..(j==1 and '   +25 HP' or '   +4 attack'),UDim2.fromScale(.22,.109),UDim2.fromScale(.51+(j-1)*.24,.85),function()
    if confirm==path then send('Evolve',path);confirm=nil else confirm=path;rebuild() end
   end,confirm==path and Color3.fromRGB(40,132,119) or nil)
  end
 else
  field(content,'Fenroth • Timberwood    /    Azuron • Stonepeak    /    Weaken bosses to 20% and press B.',.02,.82,.96,.07,gold,16)
  field(content,g and g.path and B.title(g)..'   /   Stage '..g.stage..' of 3' or 'Dismiss your active companion at level 15 to choose Dawn or Dusk here.',.02,.9,.96,.06,frost,14)
 end
end
rebuild=function()
 guideTab.BackgroundColor3=mode=='Guide' and Color3.fromRGB(71,87,160) or ink
 journalTab.BackgroundColor3=mode=='Inventory' and Color3.fromRGB(71,87,160) or ink
 treeTab.BackgroundColor3=mode=='Tree' and Color3.fromRGB(71,87,160) or ink
 preview=nil
 if roster then rosterY=roster.CanvasPosition.Y;roster=nil end

 content:ClearAllChildren()
 local g=active()
 if mode=='Guide' then guide();return end
 confirm=nil
 local editing=inspected or (state and state.active)
 if mode=='Tree' and state and state.creatures[editing] then g=state.creatures[editing] end
 local previewOnly=not g
 if not g and mode=='Inventory' then
  field(content,'Your first companion',.1,.32,.8,.14,gold,27)
  field(content,'Follow the trail outside Oakheart. Press B near a wild beast and echo its calls.',.16,.5,.68,.18,frost,16)
  return
 end
 if not g then g={nodes={},points=0,species='Wolf',level=1} end
 if mode=='Train' and state and state.creatures[editing] then
  local pet=state.creatures[editing]
  field(content,'TRAIN   /   '..C.Bestiary.title(pet)..'    •    '..(state.training or 0)..' points    •    '..(state.crowns or 0)..' crowns',.03,.015,.94,.095,gold,21)
  local rows={{'skill','Skill tree','+1 skill point',3},{'speed','Speed','+3% movement',2},{'agility','Agility','Faster turns and 2.5% shorter dodge cooldown',2},{'vitality','Vitality','+8 max HP',2}}
  for i,row in ipairs(rows) do
   local k=row[1]
   local y=.14+(i-1)*.148
   local full=k~='skill' and (pet[k] or 0)>=10
   local level=k=='skill' and pet.points..' SP' or (pet[k] or 0)..' / 10'
   field(content,row[2]..'    '..level,.05,y,.6,.064,sea,17)
   field(content,row[3],.05,y+.063,.6,.053,frost,14)
   local ok=not state.summoned and not full and (state.training or 0)>=row[4]
   button(content,full and 'Max' or state.summoned and 'Recall first' or 'Spend '..row[4]..' pts',UDim2.fromScale(.28,.105),UDim2.fromScale(.68,y),function()
    if ok then send('Train',{index=editing,seed=pet.seed,stat=k}) end
   end,ok and Color3.fromHex('186B66') or ink)
  end
  button(content,'View powers',UDim2.fromScale(.42,.105),UDim2.fromScale(.05,.76),function() mode='Tree';chosen=nil;rebuild() end)
  button(content,'Duel nearby player',UDim2.fromScale(.43,.105),UDim2.fromScale(.52,.76),function()
   panel.Visible=false;send('Spar')
  end)
  field(content,'Duels use your summoned lead. Both players must join within 30 studs. Tap again to cancel.',.04,.895,.92,.078,frost,13)
  return
 end
 if mode=='Inventory' then
 drawJournal()
 else
 constellation(g)
 local n=chosen and Paths.node(g,chosen)
 local sheet=frame(content,UDim2.fromScale(.255,.98),UDim2.fromScale(.743,.01),ink)
 edge(sheet,gold:Lerp(ink,.3));F.trim(sheet,gold)
 local function cycle(step)
  if previewOnly then return end
  inspected=(editing-1+step)%#state.creatures+1
  chosen=nil;rebuild()
 end
 button(sheet,'‹',UDim2.fromScale(.16,.108),UDim2.fromScale(.025,.025),function() cycle(-1) end)
 button(sheet,'›',UDim2.fromScale(.16,.108),UDim2.fromScale(.815,.025),function() cycle(1) end)
 field(sheet,previewOnly and 'Preview' or '#'..editing..'  '..(g.bossName or g.species)..'\n'..g.points..' SP',.19,.02,.62,.118,gold,15)
 local function assign(i,id)
  if not state.summoned then send('Equip',{index=editing,seed=g.seed,slot=i,id=id}) end
 end
 if n then
  button(sheet,'Loadout',UDim2.fromScale(.62,.105),UDim2.fromScale(.19,.16),function() chosen=nil;rebuild() end)
  field(sheet,n.name,.03,.29,.94,.09,Color3.new(1,1,1),19)
  field(sheet,(effects[n.kind] or n.kind)..'\n'..n.cd..'s   •   '..n.cost..' energy'..(n.bonus and '\n'..n.bonus or ''),.04,.39,.92,.125,frost,13)
  if previewOnly then
   field(sheet,'Bond with a creature to spend skill points.',.08,.58,.84,.2,gold,14)
   return
  end
  local can=g.nodes[chosen] or not n.requires or g.nodes[n.requires]
  field(sheet,state.summoned and 'Dismiss to edit' or not can and 'Needs '..Paths.node(g,n.requires).name or g.nodes[chosen] and 'Choose an ability slot' or 'Costs one point',.03,.535,.94,.095,gold,13)
  local unlocked=g.nodes[chosen]
  button(sheet,unlocked and 'Learned' or 'Learn',UDim2.fromScale(.86,.105),UDim2.fromScale(.07,.65),function()
   if not state.summoned and can and not unlocked and g.points>0 then send('Skill',{index=editing,seed=g.seed,id=chosen}) end
  end,unlocked and Color3.fromRGB(27,97,86) or nil)
  if unlocked then
   for i=1,4 do
    button(sheet,tostring(i),UDim2.fromScale(.19,.12),UDim2.fromScale(.06+(i-1)*.23,.81),function()
     assign(i,chosen)
    end,(g.slots or {})[i]==chosen and Color3.fromRGB(146,99,42) or nil)
   end
  end
 else
  field(sheet,'Equipped powers',.06,.16,.88,.09,frost,17)
  for i,id in ipairs(g.slots or {'Bolt','Burst','Mend','Rush'}) do
   local n=Paths.node(g,id)
   local power=n or C.Powers[id]
   local tint=({gold,Color3.fromHex("FF9992"),sea,Color3.fromHex("AFB9FF")})[i]
   local row=button(sheet,'',UDim2.fromScale(.87,.105),UDim2.fromScale(.065,.27+(i-1)*.12),function()
    if n then chosen=id;rebuild() end
   end,ink:Lerp(tint,.12))
   edge(row,tint:Lerp(ink,.52))
   local icon=Instance.new("Frame",row)
   icon.BackgroundTransparency=1;icon.AnchorPoint=Vector2.one*.5
   icon.Size=UDim2.fromOffset(24,24);icon.Position=UDim2.fromScale(.135,.5)
   drawIcon(icon,n and n.kind or id,tint)
   field(row,power and (power.name or id) or id,.24,.09,.59,.44,tint,15).TextXAlignment=Enum.TextXAlignment.Left
   if power then
    field(row,power.cost..' energy  ·  '..power.cd..'s',.24,.55,.7,.31,frost,12).TextXAlignment=Enum.TextXAlignment.Left
   end
   field(row,tostring(i),.83,.09,.13,.42,gold,13)
  end
  field(sheet,'Drag to pan  •  Scroll to zoom\nGold edges mark personal powers.\nAllies rotate learned skills.',.06,.76,.88,.21,gold,13)
 end

 end
end
local function toggle(m) if gui:GetAttribute('Talking') or gui:GetAttribute('MapOpen') or bond then return end;panel.Visible=not panel.Visible or mode~=m;mode=m; if panel.Visible then rebuild() end end
local journalButton=button(gui,'I Journal',UDim2.fromOffset(95,36),UDim2.new(1,-210,0,15),function() toggle('Inventory') end);local powersButton=button(gui,'K Powers',UDim2.fromOffset(95,36),UDim2.new(1,-105,0,15),function() toggle('Tree') end)
for i,b in {journalButton,powersButton} do
 b.Size=UDim2.fromOffset(108,42)
 Art.add(b,i==1 and "Journal" or "Bolt",UDim2.fromOffset(6,6),UDim2.fromOffset(29,29))
 local text=label(b,i==1 and "Journal" or "Powers",UDim2.fromOffset(66,29),UDim2.fromOffset(36,6))
 Instance.new("UITextSizeConstraint",text).MaxTextSize=15
 b.TextTransparency=1
end
local scale=Instance.new('UIScale',hud)
local function layout()
 local size=gui.AbsoluteSize
 scale.Scale=math.clamp(math.min((size.X-24)/316,size.Y/420),.65,1)
 local narrow=size.X<565
 hud.Formation.Position=UDim2.fromOffset(0,size.X<705 and 181+54/scale.Scale or 181)
 local mini=hud.Formation:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",hud.Formation)
 mini.Scale=math.clamp((size.Y-174*scale.Scale-135-(size.X<705 and 54 or 0))/(154*scale.Scale),.56,1)
 for _,obj in gui:GetChildren() do
  if obj:IsA('TextButton') and obj.Name~='Trail' then
   local slot=obj==journalButton and 3 or obj==powersButton and 2 or 1
   local row=size.X<705
   local width=math.min(108,math.floor((size.X-35)/3))
   obj.Size=UDim2.fromOffset(width,42)
   obj.Position=UDim2.new(1,-5-slot*(width+7),0,row and math.ceil(174*scale.Scale)+20 or 11)
  end
 end
 if size.X>=1050 then
  local width=math.min(512,size.X-735)
  notice.Size=UDim2.fromOffset(width,25)
  notice.Position=UDim2.new(.5,-width/2,0,math.max(66,math.ceil(size.Y*.08)))
 else
  notice.Size=UDim2.new(.48,0,0,25)
  notice.Position=UDim2.new(.26,0,0,math.ceil(174*scale.Scale)+(narrow and 60 or 18))
 end
end
gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
layout()
panel:GetPropertyChangedSignal('Visible'):Connect(function()
 if not panel.Visible then inspected=nil;preview=nil end
 if panel.Visible then
  panelScale.Scale=.94
  game:GetService('TweenService'):Create(panelScale,TweenInfo.new(.2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Scale=1}):Play()
 end
 hud.Visible=not panel.Visible
 bar.Visible=not panel.Visible
 notice.Visible=not panel.Visible
end)
local challenge=frame(gui,UDim2.fromScale(.89,.57),UDim2.fromScale(.5,.51),ink)
challenge.Name='BondTrial'
challenge.AnchorPoint=Vector2.new(.5,.5)
Instance.new('UISizeConstraint',challenge).MaxSize=Vector2.new(520,300)
edge(challenge,gold);F.trim(challenge)
challenge.Visible=false
local trialTitle=field(challenge,'',.04,.055,.92,.085,gold,15)
local cue=field(challenge,'',.04,.17,.92,.16,Color3.new(1,1,1),29)
local guide=field(challenge,'',.03,.35,.94,.08,frost,14)
local track=frame(challenge,UDim2.fromScale(.88,.02),UDim2.fromScale(.06,.48),ink)
local timer=Instance.new('Frame',track)
timer.BorderSizePixel=0
timer.BackgroundColor3=gold
local actions={'Soothe','Feed','Approach'}
local tints={Color3.fromRGB(112,209,250),Color3.fromRGB(123,226,162),gold}
local keys={}
local cueSound=Instance.new('BindableEvent',gui)
cueSound.Name='LocalCue'
local function answer(i)
 if not bond or not bond.ready or bond.waiting then return end
 bond.waiting=workspace:GetServerTimeNow()
 send('Respond',{action=i,step=bond.step,token=bond.token})
end
for i,name in ipairs(actions) do
 keys[i]=button(challenge,i..'   '..name,UDim2.fromScale(.28,.19),UDim2.fromScale(.05+(i-1)*.31,.56),function() answer(i) end,ink)
 edge(keys[i],tints[i])
 Art.add(keys[i],({"Heart","Leaf","Rush"})[i],UDim2.fromScale(.38,-.19),UDim2.fromScale(.24,.39))
end
local bind=button(challenge,'',UDim2.fromScale(.57,.128),UDim2.fromScale(.05,.835),function()
 if bond and bond.ready and bond.step==1 and not bond.waiting and bond.round<3 then
  bond.waiting=workspace:GetServerTimeNow();send('Bind',bond.token)
 end
end,ink:Lerp(sea,.3))
edge(bind,sea)
button(challenge,'Release  /  B',UDim2.fromScale(.29,.128),UDim2.fromScale(.66,.835),function() send('CancelBond') end)
local beats={}
local function showBond(data)
 for _,b in ipairs(beats) do b:Destroy() end
 table.clear(beats)
 for i=1,#data.pattern do
  beats[i]=F.line(challenge,UDim2.fromScale(.5+(i-(#data.pattern+1)/2)*.045,.793),UDim2.fromOffset(7,7),rim,0,45)
 end
 panel.Visible=false
 bind.Text='';bind.Active=false
 bond=data
 bond.step=1
 hud.Visible=false
 bar.Visible=false
 notice.Visible=false
 challenge.Visible=true
 trialTitle.Text=string.upper(data.species)..'    /    TRUST '..data.round..' OF 3    /    STRESS '..data.stress..' OF '..(data.limit or 2)
end
local function trial(now)
 local q=bond
 local index=math.floor((now-q.start)/q.beat)+1
 local count=#q.pattern
 q.ready=index>count and now<q.deadline
 bind.Active=q.ready and q.step==1 and q.round<3
 bind.Text=q.round==3 and 'Finish for 100% trust' or q.step>1 and 'Building trust…' or (q.ready and 'Risk bond  •  ' or 'Early chance  •  ')..q.chance..'%'
 bind.TextColor3=bind.Active and sea or frost
 if q.waiting and now-q.waiting>.65 then q.waiting=nil end
 local activeCue=index>=1 and index<=count and ((now-q.start)%q.beat)<q.beat*.8 and q.pattern[index]
 for i,b in ipairs(beats) do b.BackgroundColor3=q.ready and i<q.step and sea or not q.ready and i==index and gold or rim end
 if activeCue and q.played~=index then q.played=index;cueSound:Fire(activeCue) end
 cue.TextColor3=activeCue and tints[activeCue] or Color3.new(1,1,1)
 if index<1 then cue.Text=q.result;guide.Text=q.limit==3 and 'Calming ration used  •  One extra mistake allowed' or 'Memorize the calls. Repeat them in order.'
 elseif index<=count then
  cue.Text=activeCue and actions[activeCue] or '·'
  guide.Text='WATCH     '..index..'  /  '..count
 else
  cue.Text=q.round<3 and q.step==1 and 'Repeat or risk a bond' or 'Your turn'
  guide.Text=q.step==1 and q.round<3 and 'Repeat for better odds. A failed roll ends this attempt.' or 'Repeat the pattern     '..(q.step-1)..'  /  '..count
 end
 for i,key in ipairs(keys) do
  key.BackgroundColor3=i==activeCue and tints[i] or q.ready and ink:Lerp(tints[i],.24) or ink
  key.TextColor3=i==activeCue and ink or tints[i]
 end
 local open=q.start+q.beat*count
 timer.Size=UDim2.fromScale(math.clamp((q.deadline-now)/(q.deadline-open),0,1),1)
end
journalButton.BackgroundColor3=Color3.fromHex("16515C")
powersButton.BackgroundColor3=Color3.fromHex("16515C")
local function menus()
 gui:SetAttribute("InMenu",panel.Visible)
 gui:SetAttribute("Bonding",challenge.Visible)
 local show=not challenge.Visible and not panel.Visible
 journalButton.Visible=show
 powersButton.Visible=show
 if not show then hud.Visible=false;bar.Visible=false;notice.Visible=false end
end
panel:GetPropertyChangedSignal('Visible'):Connect(menus)
challenge:GetPropertyChangedSignal('Visible'):Connect(menus)
local finder=button(gui,'',UDim2.new(.8,0,0,52),UDim2.new(.5,0,1,-24),function() send('Tame') end,ink)
finder.Name='Trail'
finder.AnchorPoint=Vector2.new(.5,1)
Instance.new('UISizeConstraint',finder).MaxSize=Vector2.new(435,52)
edge(finder,gold)
finder.Visible=false
local lastScan=0
local function trail(now)
 if now-lastScan<.16 then return end
 lastScan=now
 local empty=state and not active() and not panel.Visible and not bond
 finder.Visible=empty==true
 if gui:GetAttribute('Talking') then bar.Visible=false;finder.Visible=false;return end
 if empty then
  bar.Visible=false
  local root=P.Character and P.Character:FindFirstChild('HumanoidRootPart')
  local world=workspace:FindFirstChild('BeastboundRuntime')
  local camera=workspace.CurrentCamera
  if not root or not world or not camera then return end
  local best,beast=math.huge,nil
  for _,m in world:GetChildren() do
   local index=m:GetAttribute('WildIndex')
   if index and index<=7 and m.PrimaryPart then
    local d=(root.Position-m.PrimaryPart.Position).Magnitude
    if d<best then best=d;beast=m end
   end
  end
  if beast then
   local relative=camera.CFrame:PointToObjectSpace(beast.PrimaryPart.Position)
   local direction=math.abs(relative.X)>math.abs(relative.Z)*.6 and (relative.X>0 and 'RIGHT' or 'LEFT') or relative.Z>0 and 'BEHIND' or 'AHEAD'
   finder.Text=best<=12 and ('B    /    Bond with '..beast.Name) or ('Wild '..beast.Name..'     •     '..math.floor(best)..' studs     /     '..direction)
   finder.TextColor3=best<=12 and gold or frost
  else finder.Text='Search the outskirts of Oakheart' end
 elseif not panel.Visible and not bond then bar.Visible=true end
end
local warning=frame(gui,UDim2.new(.58,0,0,48),UDim2.new(.5,0,0,64),Color3.fromRGB(68,26,34))
warning.AnchorPoint=Vector2.new(.5,0)
Instance.new('UISizeConstraint',warning).MaxSize=Vector2.new(360,48)
edge(warning,Color3.fromRGB(255,123,87))
local warnText=field(warning,'',.025,.1,.95,.72,Color3.fromRGB(255,226,194),15)
local countdown=Instance.new('Frame',warning)
countdown.BorderSizePixel=0
countdown.BackgroundColor3=Color3.fromRGB(255,108,80)
warning.Visible=false
F.trim(warning,Color3.fromHex('FF9B72'))
local threat
local function warnPlayer(data)
 threat=data
 data.start=workspace:GetServerTimeNow()
 warning.Visible=true
 warning.Position=gui.AbsoluteSize.X<705 and UDim2.new(.5,0,.62,-24) or UDim2.new(.5,0,0,64)
 local advice=data.targetKind=="Player" and "MOVE OUT OF THE CIRCLE" or data.targetKind=="Ally" and "X   RETREAT" or "Z  DODGE    C  GUARD    V  COUNTER"
 warnText.Text=string.upper(data.name)..'\n'..advice
 local disc=Instance.new('Part')
 disc.Name='DangerZone'
 disc.Shape=Enum.PartType.Cylinder
 disc.Anchored=true
 disc.CanTouch=false
 disc.CanQuery=false
 disc.CanCollide=false
 disc.CastShadow=false
 disc.Material=Enum.Material.Neon
 disc.Color=Color3.fromRGB(255,65,33)
 disc.Transparency=.73
 disc.Size=Vector3.new(.08,data.radius*2,data.radius*2)
 disc.CFrame=CFrame.new(data.center+Vector3.yAxis*.16)*CFrame.Angles(0,0,math.pi/2)
 disc.Parent=workspace
 local duration=math.max(.05,data.at-data.start)
 game:GetService('TweenService'):Create(disc,TweenInfo.new(duration),{Transparency=.41}):Play()
 game:GetService('Debris'):AddItem(disc,duration)
end

local conversation=frame(gui,UDim2.fromScale(.88,.35),UDim2.fromScale(.5,.79),ink)
conversation.Name='RangerPanel';conversation.AnchorPoint=Vector2.new(.5,.5)
Instance.new('UISizeConstraint',conversation).MaxSize=Vector2.new(720,240)
conversation.Visible=false;edge(conversation,gold)
local function closeTalk()
 conversation.Visible=false;gui:SetAttribute('Talking',false);bar.Visible=not bond
end
local function badge(key)
 Art.add(conversation,key,UDim2.fromScale(.027,.026),UDim2.fromScale(.072,.175))
end
local function ranger(kind,data)
 if kind=='PracticeEnd' then closeTalk();if data~='' and data~='You won! Well played.' then notify(data) end;return end
 panel.Visible=false;conversation.Visible=true;gui:SetAttribute('Talking',true);bar.Visible=false
 for _,v in ipairs(conversation:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
 F.trim(conversation,gold)
 local duel=kind=='Practice'
 badge(duel and 'Bolt' or 'Journal')
 field(conversation,duel and ('ROUND '..data.round..'    /    '..data.mine..'   '..data.hp..' HP      vs      '..data.pet..'   '..data.rival..' HP') or data.name..'   /   '..string.upper(data.kind)..'     •     '..data.standing..'   '..data.trust..'    /    REP '..data.rep,.115,.04,.84,.18,gold,17)
 field(conversation,data.text,.04,.23,.92,.16,frost,16)
 field(conversation,data.pvp and ('Against '..data.name..'   •   Strike beats Feint, Feint beats Guard, Guard beats Strike') or duel and (data.name..' prepares '..data.move..'   •   Strike beats Feint, Feint beats Guard, Guard beats Strike') or (data.pet and data.pet..'    •    Training '..data.rank..' / 20    •    Friendly duel available' or 'Scouting for a new partner'),.04,.41,.92,.21,Color3.new(1,1,1),15)
 local actions=duel and {'Strike','Guard','Feint','Leave'} or data.pet and {'Quest','Duel','Hint','Release','Leave'} or {'Quest','Hint','Leave'}
 for i,a in ipairs(actions) do
  button(conversation,a=='Quest' and data.quest or a=='Release' and 'Set free' or a,UDim2.fromScale(.94/#actions-.012,.235),UDim2.fromScale(.036+(i-1)*.94/#actions,.675),function()
   send(data.pvp and 'SparMove' or 'Ranger',{action=a,id=data.id,round=data.round})
   if a=='Leave' and not duel then closeTalk() end
  end,i==1 and Color3.fromRGB(30,115,104) or nil)
 end
end
local function market(message)
 panel.Visible=false;conversation.Visible=true;gui:SetAttribute('Talking',true);bar.Visible=false
 for _,v in ipairs(conversation:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
 F.trim(conversation)
 badge("Crown")
 field(conversation,"OAKHEART   /   EXCHANGE        "..(state and state.crowns or 0).." CROWNS",.108,.038,.84,.135,gold,17)
 field(conversation,message,.035,.20,.93,.12,frost,15)
 local seals=state and state.seals or {}
 for i=1,7 do
  local stamped=seals[tostring(i)]
  F.line(conversation,UDim2.fromScale(.5+.047*(i-4),.388),UDim2.fromOffset(10,10),stamped and sea or rim,0,45)
 end
 field(conversation,"Ranger passport   •   Pin gates on M and hold R beneath the arch",.03,.45,.94,.108,sea,13)
 for i,item in ipairs({"Manual","Feast","Leave"}) do
  local text=({"Skill manual   /   60 CR\n+1 skill point","Feast   /   12 CR\nRestore HP and energy","Leave"})[i]
  button(conversation,text,UDim2.fromScale(i==3 and .18 or .356,.265),UDim2.fromScale(.035+(i-1)*.374,.625),function()
   if item=="Leave" then closeTalk() else send("Buy",item) end
  end,i==1 and Color3.fromHex("27776E") or card)
 end
end
local tracking=frame(gui,UDim2.fromOffset(302,76),UDim2.fromOffset(15,196),card)
tracking.Name="FieldAssignment";tracking.Visible=false;edge(tracking,rim)
F.trim(tracking,sea)
Art.add(tracking,"Map",UDim2.fromOffset(6,4),UDim2.fromOffset(23,23))
local jobTitle=field(tracking,'',.11,.07,.85,.27,gold,13)
local jobBody=field(tracking,'',.04,.37,.92,.55,frost,14)
local taskActive=false
local signature=''
remote.OnClientEvent:Connect(function(kind,s,book)
 if kind=='Market' then market(s);return end
 if kind=='Tactic' then notify(s);return end
 if kind=='FieldTask' then
  taskActive=s and true or false
  if s then
   jobTitle.Text=string.upper(s.name)..'    /    '..(s.ready and 'RETURN' or string.upper(s.kind))
   jobBody.Text=s.ready and 'Find '..s.name..' and choose Collect. Open M for the trail.' or s.text
  end
  return
 end
 if kind=='Ranger' or kind=='Practice' or kind=='PracticeEnd' then ranger(kind,s);return end
 if kind=='Bond' then closeTalk();showBond(s);return
 elseif kind=='Step' then
  if bond and s.token==bond.token then bond.step=s.step;bond.waiting=nil end
  return
 elseif kind=='Hatch' then
  require(script.Parent.HatchReveal)(gui,s,book)
  return
 elseif kind=='BondEnd' then
  if state and book then state.research=book end
  bond=nil;challenge.Visible=false;notice.Visible=true;bar.Visible=true;hud.Visible=true;notify(s);return
 elseif kind=='Warning' then warnPlayer(s);return
 elseif kind=='SkillCue' then notify(s.species..'   /   '..s.text);return
 elseif kind~='State' then return end
 if not s.creatures then
  if not state then send('Sync');return end
  s.creatures=state.creatures;s.research=state.research
  if s.creatures[s.active] then s.creatures[s.active].mastery=s.mastery end
 end
 if state and state.active~=s.active then inspected=nil end;state=s;local g=active();updateHud(s,g);if s.message then notify(s.message) end;local sig=g and (tostring(s.research and s.research.enabled)..':'..tostring(s.active)..':'..tostring(g.charm)..':'..#s.creatures..':'..g.points..':'..g.level..':'..g.xp..':'..tostring(g.path)..':'..tostring(s.summoned)..':'..table.concat(s.party or {},',')..':'..tostring((s.lockUntil or 0)>workspace:GetServerTimeNow())..':'..table.concat(slots(),',')) or 'empty';local view=inspected and s.creatures[inspected]
 if view then sig..='/'..view.seed..'/'..view.points..'/'..table.concat(view.slots or {},',') end
 sig..='/'..tostring(s.training)..'/'..tostring(s.crowns)
 if sig~=signature then signature=sig;if panel.Visible then rebuild() end elseif preview and preview.info and g and (not inspected or inspected==s.active) and preview.mastery~=(g.mastery or 0) then preview.mastery=g.mastery or 0;preview.info.Text=string.format('%d skill points     •     %d mastery',g.points,preview.mastery) end end)
local mouse=P:GetMouse();mouse.Button1Down:Connect(function() if gui:GetAttribute("Welcome") or gui:GetAttribute("Pack") or conversation.Visible or bond or panel.Visible or gui:GetAttribute("MapOpen") then return end;local m=mouse.Target and mouse.Target:FindFirstAncestorOfClass('Model');if m and m:GetAttribute('WildIndex') then selected=m:GetAttribute('WildIndex');notify('Target: '..m.Name) end end)
Input.InputBegan:Connect(function(i,processed) if processed or gui:GetAttribute("Welcome") or gui:GetAttribute("Pack") or conversation.Visible or gui:GetAttribute("MapOpen") then return end;local k=i.KeyCode.Name;if bond then
  if k=='B' then send('CancelBond') end
  local i=({One=1,Two=2,Three=3})[k]
  if i then answer(i) end
  return
 end;if k=="Y" and not panel.Visible then cycleOrder();return end;if reactionKeys[k] and not panel.Visible then send('React',reactionKeys[k]);return end;if k=='J' then toggle('Guide');return elseif k=='I' then toggle('Inventory');return elseif k=='K' then toggle('Tree');return end;local map={T=1,E=2,F=3,G=4,X=5,B=6};if map[k] then local a=commands[map[k]];send(a[2],a[2]=='Attack' and selected or nil) end;local index=({One=1,Two=2,Three=3,Four=4})[k];if index and slots()[index] then send('Power',slots()[index]) end end)
local refreshAt=0
Run.RenderStepped:Connect(function(dt)
 tracking.Visible=gui.AbsoluteSize.Y>520 and taskActive and not panel.Visible and not conversation.Visible and not bond and not threat
 animateJournal(dt or 0);local now=workspace:GetServerTimeNow();trail(now);if bond then trial(now) end
 if threat then
  local left=threat.at-now
  countdown.Size=UDim2.new(math.clamp(left/math.max(.01,threat.at-threat.start),0,1),0,0,3)
  countdown.Position=UDim2.new(0,0,1,-4)
  if left<=0 then threat=nil;warning.Visible=false end
 end
 if bar.Visible and now>=refreshAt then refreshAt=now+.066;updateSlots(now) end end)
send('Sync');task.delay(3,function() send('Sync') end)
