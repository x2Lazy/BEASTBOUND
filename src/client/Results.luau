-- A small passive reward feed. It never takes focus from combat or opens a menu.
return function(ui,layer)
 local feed=Instance.new("Frame",layer)
 feed.Name="HuntRewards";feed.BackgroundTransparency=1
 feed.AnchorPoint=Vector2.new(.5,0);feed.Position=UDim2.fromScale(.5,.135)
 feed.Size=UDim2.fromScale(.48,.28)
 Instance.new("UISizeConstraint",feed).MaxSize=Vector2.new(310,162)
 local stack=Instance.new("UIListLayout",feed)
 stack.Padding=UDim.new(0,4);stack.SortOrder=Enum.SortOrder.LayoutOrder
 local sequence=0
 return function(d)
  sequence+=1
  local card=Instance.new("Frame")
  card.Name="Result";card.LayoutOrder=sequence
  card.Size=UDim2.new(1,0,.33,-4);card.BackgroundColor3=Color3.fromHex("101633")
  card.BackgroundTransparency=.07;card.BorderSizePixel=0
  Instance.new("UICorner",card).CornerRadius=UDim.new(0,9)
  local earned=d.earned
  local tint=d.kind=="Rest" and "FF9689" or d.kind=="Boss" and "71DFFF" or "F6CE77"
  local line=Instance.new("UIStroke",card);line.Color=Color3.fromHex(tint);line.Transparency=.39
  ui.text(card,d.name..(d.kind=="Rest" and " is resting" or " defeated"),.05,.07,.9,.39,15,tint)
  ui.text(card,earned and string.format("+%d crowns    +%d training    +%d XP",earned.cash,earned.points,earned.xp)
   or d.kind=="Rest" and "Summon again after recovery" or "Practice win • Reward on cooldown",.05,.52,.9,.38,13)
  require(game.ReplicatedStorage.BeastboundShared.Filigree).wash(card)
  card.Parent=feed
  for _,v in feed:GetChildren() do
   if v:IsA("Frame") and v.LayoutOrder<=sequence-3 then v:Destroy() end
  end
  task.delay(3,function() card:Destroy() end)
 end
end
