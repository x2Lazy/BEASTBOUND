-- Shared enamel, brass and compass motifs for screen and world interfaces.
local F={}
local H=Color3.fromHex
local Tween=game:GetService("TweenService")
function F.wash(o)
 local g=o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",o)
 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,H("FFFAE8")),ColorSequenceKeypoint.new(.47,H("EDF8FF")),ColorSequenceKeypoint.new(1,H("96B6CB"))})
 g.Rotation=77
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
 local col=tint or H("F4CD86")
 for i=0,1 do
  local side=1-2*i
  F.line(o,UDim2.new(i,side*25,0,1),UDim2.fromOffset(32,2),col,.18)
  F.line(o,UDim2.new(i,side*10,0,2),UDim2.fromOffset(6,6),col,0,45)
  F.line(o,UDim2.new(i,side*2,1,-13),UDim2.fromOffset(2,13),col,.26)
 end
end
function F.bevel(o,stroke)
 local grad=F.wash(o)
 local edge=Instance.new("UIGradient",stroke)
 edge.Rotation=32;edge.Color=ColorSequence.new(H("FFFBD7"),H("70BFD0"))
 if not o:IsA("TextButton") then return end
 o.AutoButtonColor=false
 local function sheen(isOver,down)
  Tween:Create(grad,TweenInfo.new(.16),{Offset=Vector2.new(0,down and -.35 or isOver and .35 or 0)}):Play()
  Tween:Create(stroke,TweenInfo.new(.16),{Transparency=isOver and 0 or .18,Thickness=isOver and 2 or 1}):Play()
 end
 o.MouseEnter:Connect(function() sheen(true) end)
 o.MouseLeave:Connect(function() sheen(false) end)
 o.MouseButton1Down:Connect(function() sheen(true,true) end)
 o.MouseButton1Up:Connect(function() sheen(false) end)
end
function F.plate(l,color)
 local stroke=Instance.new("UIStroke",l);stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 stroke.Color=color;stroke.Transparency=.22
 F.wash(l)
 for i=0,1 do F.line(l,UDim2.new(i,5-10*i,.42,0),UDim2.fromOffset(5,5),color,.08,45) end
end
return F
