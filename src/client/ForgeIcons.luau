-- Render the small static icon tiles without cloud uploads or editable-image permissions.
-- Bake once per menu. Each row uses four 19-stop gradients sharing their edge texels.
local tiles=require(script.Parent.Sheet)
return function(parent,id)
 local src=tiles[id]
 if not src then return false end
 local icon=Instance.new("Frame")
 icon.BackgroundTransparency=1;icon.Name="Forge"..id
 icon.AnchorPoint=Vector2.new(.5,.5);icon.Position=UDim2.fromScale(.5,.475)
 icon.Size=UDim2.fromScale(.94,.45)
 Instance.new("UIAspectRatioConstraint",icon)
 for y=0,72 do
  for x=0,54,18 do
   local colors,alpha={},{}
   local visible=false
   for j=0,18 do
    local offset=(y*73+x+j)*4
    local word=tonumber(src:sub(offset+1,offset+4),16)
    local r=math.floor(word/2048)*255/31
    local g=math.floor(word/32)%64*255/63
    local b=word%32*255/31
    local peak=math.max(r,g,b)
    local opacity=math.clamp(math.max(peak-math.min(r,g,b)-13,peak-165)/19,0,1)
    visible=visible or opacity>0
    colors[j+1]=ColorSequenceKeypoint.new(j/18,Color3.fromRGB(r,g,b))
    alpha[j+1]=NumberSequenceKeypoint.new(j/18,1-opacity)
   end
   if visible then
    local row=Instance.new("Frame")
    row.BorderSizePixel=0;row.BackgroundColor3=Color3.new(1,1,1)
    row.Position=UDim2.fromScale(x/72,y/73);row.Size=UDim2.new(.25,1,1/73,1)
    local brush=Instance.new("UIGradient",row)
    brush.Color=ColorSequence.new(colors);brush.Transparency=NumberSequence.new(alpha)
    row.Parent=icon
   end
  end
 end
 icon.Parent=parent
 return true
end
