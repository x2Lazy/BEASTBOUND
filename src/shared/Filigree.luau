-- Shared enamel, brass and compass motifs for screen and world interfaces.
local F={}
local H=Color3.fromHex
local Tween=game:GetService("TweenService")
function F.wash(o)
 local g=o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",o)
 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,H("FFFFFF")),ColorSequenceKeypoint.new(.26,H("ECEFFF")),ColorSequenceKeypoint.new(1,H("8081AB"))})
 g.Rotation=79
 return g
end
function F.line(parent,position,size,color,transparency,angle)
 local a=Instance.new("Frame");a.BorderSizePixel=0;a.Name="Inlay"
 a.Position=position;a.Size=size;a.AnchorPoint=Vector2.new(.5,.5)
 a.BackgroundColor3=color;a.BackgroundTransparency=transparency or 0;a.Rotation=angle or 0
 a.Parent=parent
 return a
end
function F.trim(o,tint)
 for _,side in {-.5,.5} do
  local a=F.line(o,UDim2.new(.5+side*.69,0,0,2),UDim2.fromOffset(7,7),tint or H("FFD275"),.05,45)
  a.ZIndex=o.ZIndex+1
 end
 local col=tint or H("FFD275")
 local top=F.line(o,UDim2.new(.5,0,0,1),UDim2.new(.62,0,0,2),col,.12)
 local fade=Instance.new("UIGradient",top)
 fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.12),NumberSequenceKeypoint.new(1,1)})
end
function F.bevel(o,stroke)
 local grad=F.wash(o)
 local edge=Instance.new("UIGradient",stroke)
 edge.Rotation=52
 edge.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,H("FFF2C9")),ColorSequenceKeypoint.new(.33,H("FFFDF9")),ColorSequenceKeypoint.new(.66,H("7774A8")),ColorSequenceKeypoint.new(1,H("E0DCFF"))})
 if not o:IsA("TextButton") then return end
 o.AutoButtonColor=false
 local function sheen(isOver,down)
  Tween:Create(grad,TweenInfo.new(.16),{Offset=Vector2.new(0,down and -.35 or isOver and .35 or 0)}):Play()
  Tween:Create(stroke,TweenInfo.new(.16),{Transparency=isOver and 0 or .18,Thickness=isOver and 2 or 1}):Play()
 end
 o.SelectionGained:Connect(function() sheen(true) end)
 o.SelectionLost:Connect(function() sheen(false) end)
 o.MouseEnter:Connect(function() sheen(true) end)
 o.MouseLeave:Connect(function() sheen(false) end)
 o.MouseButton1Down:Connect(function() sheen(true,true) end)
 o.MouseButton1Up:Connect(function() sheen(false) end)
end
function F.plate(l,color)
 local stroke=Instance.new("UIStroke",l);stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 stroke.Color=color;stroke.Transparency=.22
 l.BackgroundColor3=H("103640");l.BackgroundTransparency=.06;F.wash(l)
 for i=0,1 do F.line(l,UDim2.new(i,5-10*i,.42,0),UDim2.fromOffset(5,5),color,.08,45) end
end
return F
