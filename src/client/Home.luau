local Art=require(script.Parent.Artwork)
local Rig=require(game.ReplicatedStorage.BeastboundShared.PreviewRig)
return function(ui,p,s)
 local t=ui.theme
 local narrow=p.Parent.AbsoluteSize.X<p.Parent.AbsoluteSize.Y
 if not narrow then
  local halo=require(script.Parent.Astral).art(p.Parent,"rim",.753,.5,.71,.48)
  if halo then
   Instance.new("UIAspectRatioConstraint",halo).AspectRatio=1
   if not game.Players.LocalPlayer:GetAttribute("StillUI") then
    game:GetService("TweenService"):Create(halo,TweenInfo.new(90,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=360}):Play()
   end
  end
 end
 local vp=Instance.new("ViewportFrame",narrow and p or p.Parent)
 vp.BackgroundTransparency=1
 vp.Position=narrow and UDim2.fromScale(.62,.01) or UDim2.fromScale(.49,.1)
 vp.Size=narrow and UDim2.fromScale(.36,.22) or UDim2.fromScale(.51,.8)
 vp.Ambient=Color3.fromHex("BBD3CD");vp.LightColor=Color3.fromHex("FFD178")
 local rig=Rig.new("Northwind",Color3.fromHex(t.gold),412)
 Rig.pose(rig,Vector3.zero,0,false,false,0);rig.model.Parent=vp
 s.wings={}
 for _,v in rig.parts do
  if v.g and v.g:sub(1,4)=="wing" then
   local side=tonumber(v.g:sub(5))
   table.insert(s.wings,{side=side,p=v.p,cf=v.cf,pivot=CFrame.new(.78*side*rig.scale,2.48*rig.scale,0)})
  end
 end
 s.cam=Instance.new("Camera",vp);s.scale=rig.scale;vp.CurrentCamera=s.cam;s.cam.FieldOfView=40
 Art.add(p,"Crest",UDim2.fromScale(.08,.085),UDim2.fromScale(.12,.105))
 ui.text(p,"T H E   W I L D S",.23,.11,.38,.055,16,t.gold)
 local word=ui.text(p,"BEASTBOUND",.075,.232,.855,.146,74)
 word.Font=Enum.Font.Garamond
 local rule=ui.box(p,.08,.392,.84,.004,t.gold)
 local fade=Instance.new("UIGradient",rule);fade.Transparency=NumberSequence.new(0,1)
 ui.text(p,"Follow the trails. Earn a creature’s trust. Explore together.",.085,.405,.81,.11,21,t.dim)
 if not s.ready then
  ui.text(p,"Opening your journal…",.08,.59,.82,.08,20)
  local bar=ui.box(p,.08,.72,.84,.02,t.surface)
  ui.box(bar,0,0,game:IsLoaded() and .67 or .33,1,t.gold)
  return
 end
 ui.text(p,"18 HABITATS      ✦      180 SPECIES",.08,.9,.84,.055,15,t.gold)
 local play=ui.button(p,s.returning and "Continue" or "Play",.08,.595,.84,.129,function() s.title=false;s.show(nil) end,true)
 ui.button(p,"Settings",.08,.756,.405,.118,function() s.show("Settings") end)
 ui.button(p,"Credits",.515,.756,.405,.118,function() s.show("Credits") end)
 return play
end
