-- Attached to the existing scaled HUD so the party hides with the journal.
local D=UDim2.fromOffset
local colors=require(game.ReplicatedStorage.BeastboundShared.Config).Colors
return function(hud,send)
 local orders={"Wedge","Circle","Spread","Assault"}
 local order="Wedge"
 local function cycle()
  send("Formation",orders[table.find(orders,order)%4+1])
 end
 local function box(parent,x,y,w,h,color,kind)
  local f=Instance.new(kind or "Frame")
  f.BorderSizePixel=0;f.BackgroundColor3=Color3.fromHex(color)
  f.Size=D(w,h);f.Position=D(x,y);f.Parent=parent
  Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
  return f
 end
 local function label(parent,x,y,w,h,size)
  local f=box(parent,x,y,w,h,"FFFFFF","TextLabel")
  f.BackgroundTransparency=1;f.Font=Enum.Font.BuilderSansBold;f.TextSize=size
  f.TextColor3=Color3.fromHex("EDF5FF");f.TextXAlignment=Enum.TextXAlignment.Left
  f.TextTruncate=Enum.TextTruncate.AtEnd;f.Text=""
  return f
 end
 local panel=box(hud,0,181,276,152,"0B1024")
 panel.Name="Formation";panel.Visible=false;panel.BackgroundTransparency=.08
 local line=Instance.new("UIStroke",panel);line.Color=Color3.fromHex("968CC4")
 local switch=box(panel,4,4,268,30,"28365C","TextButton")
 local enamel=require(game.ReplicatedStorage.BeastboundShared.Filigree)
 enamel.wash(panel);enamel.wash(switch)
 switch.Name="Cycle";switch.Text="";switch.Activated:Connect(cycle)
 local heading=label(switch,9,0,222,30,13)
 heading.TextColor3=Color3.fromHex("FFE3A2")
 label(switch,230,0,35,30,14).Text="Y  ›"
 local rows={}
 for i=1,4 do
  local y=37+(i-1)*27
  local row=box(panel,10,y,256,25,"0B1024")
  row.BackgroundTransparency=1
  local name=label(row,0,0,126,18,12)
  local role=label(row,129,0,62,18,11)
  local hp=label(row,185,0,71,18,11)
  hp.TextXAlignment=Enum.TextXAlignment.Right
  local bar=box(row,0,19,256,4,"384B6B")
  rows[i]={row,name,role,hp,box(bar,0,0,256,4,"65F6BF")}
 end
 return function(s)
  order=s.order or "Wedge"
  local team=s.squad or {}
  panel.Visible=s.summoned and #team>0
  if not panel.Visible then return end
  panel.Size=D(276,42+#team*27)
  heading.Text=string.upper(order).."   /   "..(#team+1).." IN PARTY"
  for i,r in rows do
   local a=team[i]
   r[1].Visible=a~=nil
   if a then
    local g=s.creatures[s.party[i]]
    local tint=colors[g.element]
    r[2].Text=g.species;r[3].Text=a.hp>0 and a.role or "Out"
    r[3].TextColor3=tint;r[4].Text=a.hp.." / "..a.max
    r[5].Size=UDim2.fromScale(math.clamp(a.hp/a.max,0,1),1)
    r[5].BackgroundColor3=a.hp<a.max*.25 and Color3.fromHex("FF775E") or tint
   end
  end
 end,cycle
end
