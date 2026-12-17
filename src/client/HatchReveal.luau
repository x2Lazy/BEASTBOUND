local RS=game.ReplicatedStorage.BeastboundShared
local C=require(RS.Config)
local H=require(RS.Hatch)
local Rig=require(RS.PreviewRig)
local Tween=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local hex=Color3.fromHex
local palette={"C8D8ED","66E8BC","63C4FF","C59BFF","FFCA66","FF82AC"}
local function motion(x,time,goal)
 Tween:Create(x,TweenInfo.new(time,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),goal):Play()
end
return function(gui,g,index)
 local old=gui:FindFirstChild("FirstLight")
 if old then old:Destroy() end
 local color=hex(palette[g.genes.rank])
 local card=Instance.new("TextButton")
 card.Name="FirstLight";card.Text="";card.AutoButtonColor=false
 card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.43)
 card.Size=UDim2.fromScale(.82,.7);card.BackgroundColor3=hex("0B1024")
 card.ZIndex=30;card.Parent=gui
 Instance.new("UISizeConstraint",card).MaxSize=Vector2.new(420,402)
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,20)
 local edge=Instance.new("UIStroke",card)
 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;edge.Color=color;edge.Thickness=2
 local function text(y,h,value,tint,size)
  local b=Instance.new("TextLabel",card)
  b.BackgroundTransparency=1;b.Position=UDim2.fromScale(.04,y)
  b.Size=UDim2.fromScale(.92,h);b.ZIndex=35;b.Text=value;b.TextColor3=tint
  b.TextScaled=true;b.TextWrapped=true;b.Font=Enum.Font.GothamBold
  Instance.new("UITextSizeConstraint",b).MaxTextSize=size
  return b
 end
 local crown=require(script.Parent.Astral).art(card,"rim",.5,.39,.61,.73)
 if crown then crown.ZIndex=31;Instance.new("UIAspectRatioConstraint",crown) end
 local title=text(.04,.075,"A NEW BOND",color,17)
 local name=text(.635,.10,"",hex("FFF4DB"),30)
 local detail=text(.748,.08,"",color,16)
 local footer=text(.846,.125,"Tap to reveal",hex("BED0E8"),13)
 local vp=Instance.new("ViewportFrame",card)
 vp.Size=UDim2.fromScale(.94,.49);vp.Position=UDim2.fromScale(.03,.127)
 vp.BackgroundTransparency=1;vp.ZIndex=34;vp.Ambient=hex("BCCEE2");vp.LightColor=hex("FFF0CB")
 local cam=Instance.new("Camera",vp);vp.CurrentCamera=cam;cam.FieldOfView=32
 local egg=Instance.new("Model",vp)
 for i=0,16 do
  local t=(i-8)/8.5
  local width=math.sqrt(1-t*t)*(2.45-.38*t)
  local p=Instance.new("Part",egg)
  p.Anchored=true;p.Size=Vector3.new(width,.21,width)
  p.Color=(i==4 or i==10 or i==11) and color or hex("E9E0CA")
  p.CFrame=CFrame.new(0,t*1.67,0)*CFrame.Angles(0,.4,0)
 end
 cam.CFrame=CFrame.lookAt(Vector3.new(0,.75,8),Vector3.zero)
 local reduced=player:GetAttribute("StillUI") or player:GetAttribute("ReducedFX")
 local shown=false
 local function reveal()
  if shown or not card.Parent then return end
  shown=true;egg:Destroy()
  local rig=Rig.new(g.species,C.Colors[g.element],g.seed,g)
  Rig.pose(rig,Vector3.zero,0,false,false,0);rig.model.Parent=vp
  local cf,size=rig.model:GetBoundingBox()
  local target=cf.Position
  local dst=size.Magnitude*1.76/math.min(1,math.max(.5,vp.AbsoluteSize.X/math.max(1,vp.AbsoluteSize.Y)))
  local finish=CFrame.lookAt(target+Vector3.new(.72,.24,-1).Unit*dst,target)
  cam.CFrame=finish
  if not reduced then
   cam.CFrame=CFrame.lookAt(target+Vector3.new(-.2,.34,-1).Unit*dst*1.35,target)
   motion(cam,.72,{CFrame=finish})
   card.BackgroundColor3=color:Lerp(hex("0B1024"),.62)
   motion(card,.85,{BackgroundColor3=hex("0B1024")})
  end
  title.Text=string.upper(g.genes.rarity)..(g.genes.mutation and "   ✦   MUTANT" or "")
  name.Text=g.bossName or g.species
  detail.Text=g.element.."  /  "..g.trait.."    •    2 skill points"
  footer.Text=string.format("%s%s chance   •   %s mutation chance\nJournal #%d   /   Tap to close",
   g.moonlit and "Moonlit   " or "",string.format("%.2f%%",H.odds(g.genes.rank,g.moonlit)),
   string.format("%.4g%%",H.mutantOdds(g.moonlit)),index)
 end
 card.Activated:Connect(function() if shown then card:Destroy() else reveal() end end)
 if reduced then reveal() else
  task.spawn(function()
   for i=1,9 do
    if shown or not card.Parent then return end
    egg:PivotTo(CFrame.Angles(0,i*.18,(-1)^i*i*.026))
    task.wait(.105)
   end
   reveal()
  end)
 end
 task.delay(6,function() if card.Parent then card:Destroy() end end)
end
