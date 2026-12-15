-- Extract contour lines from the terrain sampler without editable-image permissions.
-- The minimap shares the same world coordinates but omits the fine contour layer.
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
return function(host)
 local layer=host:WaitForChild("Relief")
 local step=100
 local rows={}
 local width=32
 for j=0,width do
  local row={}
  for i=0,width do
   local x,z=(i-16)*step,(j-16)*125
   row[i]={point=Vector2.new(x,z),height=A.sample(x,z)}
  end
  rows[j]=row
 end
 local drawn=0
 local function stroke(a,b,c)
  local d=(b-a)*Vector2.new(1,.8)
  if d.Magnitude<2 then return end
  local p=Instance.new("Frame");p.Name="Contour";p.BorderSizePixel=0
  p.BackgroundColor3=c;p.BackgroundTransparency=.64;p.AnchorPoint=Vector2.new(.5,.5)
  p.Position=UDim2.fromScale(.5+(a.X+b.X)/6400,.5+(a.Y+b.Y)/8000)
  p.Size=UDim2.new(d.Magnitude/3200,1,0,1)
  p.Rotation=math.deg(math.atan2(d.Y,d.X));p.Parent=layer;drawn+=1
 end
 for j=1,width do
  for i=1,width do
   local q={rows[j-1][i-1],rows[j-1][i],rows[j][i],rows[j][i-1]}
   for _,h in {16,36,65,94,123} do
    local first
    for k=1,4 do
     local a,b=q[k],q[k%4+1]
     if (a.height>=h)==(b.height>=h) then continue end
     local pt=a.point:Lerp(b.point,(h-a.height)/(b.height-a.height))
     if first then
      stroke(first,pt,h>=36 and Color3.fromHex("BFD7E0") or Color3.fromHex("C4B987"))
      first=nil
     else first=pt end
    end
   end
  end
  if j%4==0 then task.wait() end
 end
 host:SetAttribute("ContourCount",drawn)
end
