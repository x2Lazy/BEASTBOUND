local P=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
return function(ui,p,s)
 local t=ui.theme
 local first
 ui.text(p,"Settings",.065,.035,.55,.08,32)
 ui.button(p,"Back",.69,.032,.25,.086,s.back,true)
 for i,name in {"Music","SFX","UI","Ambience","Voice","Sensitivity"} do
  local y=.145+(i-1)*.088
  local key="Level"..name
  local value=P:GetAttribute(key) or (i==6 and .5 or 1)
  ui.text(p,name,.065,y,.29,.07,17)
  local rail=ui.box(p,.46,y+.025,.29,.022,t.surface)
  local fill=ui.box(rail,0,0,value,1,t.gold)
  local pct=ui.text(p,"",.86,y,.125,.07,15)
  local function change(d)
   value=math.clamp(value+d,0,1);fill.Size=UDim2.fromScale(value,1)
   pct.Text=math.round(value*100).."%"
   if d~=0 then
    P:SetAttribute(key,value)
    if i==6 then Input.MouseDeltaSensitivity=.2+value*1.6 end
   end
  end
  local minus=ui.button(p,"−",.35,y,.089,.072,function() change(-.1) end)
  if not first then first=minus end
  ui.button(p,"+",.766,y,.089,.072,function() change(.1) end)
  local slider=Instance.new("TextButton",p)
  slider.Size=UDim2.fromScale(.29,.072);slider.Position=UDim2.fromScale(.46,y)
  slider.Text="";slider.BackgroundTransparency=1;slider.Selectable=false
  local function move(io)
   change((io.Position.X-slider.AbsolutePosition.X)/slider.AbsoluteSize.X-value)
  end
  slider.InputBegan:Connect(function(io)
   if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then move(io) end
  end)
  slider.InputChanged:Connect(function(io)
   if io.UserInputType==Enum.UserInputType.Touch or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then move(io) end
  end)
  change(0)
 end
 for i,a in {"ReducedFX","Subtitles","StillUI"} do
  local label
  local function update()
   label.Text=({"Light FX","Captions","Still UI"})[i].."  "..(P:GetAttribute(a) and "On" or "Off")
  end
  local b
  b,label=ui.button(p,a,.055+(i-1)*.302,.695,.286,.095,function() P:SetAttribute(a,not P:GetAttribute(a));update() end)
  update()
 end
 local detail
 local function refresh()
  detail.Text=P:GetAttribute("FullWildlife") and "Creature detail   /   Always high" or "Creature detail   /   Auto distance"
 end
 local _,caption=ui.button(p,"Creature detail",.055,.807,.89,.085,function()
  P:SetAttribute("FullWildlife",not P:GetAttribute("FullWildlife"));refresh()
 end,true)
 detail=caption;refresh()
 ui.text(p,"Controls     P / Y   Menu    •    T   Summon    •    B   Tame\nI   Journal    •    K   Powers    •    M   Map    •    J   Guide",.065,.9,.87,.085,13,t.dim)
 return first
end
