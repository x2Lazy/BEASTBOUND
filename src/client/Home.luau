local Art=require(script.Parent.Artwork)
local Rig=require(game.ReplicatedStorage.BeastboundShared.PreviewRig)
return function(ui,p,s)
 local t=ui.theme
 local narrow=p.Parent.AbsoluteSize.X<p.Parent.AbsoluteSize.Y
 local vp=Instance.new("ViewportFrame",narrow and p or p.Parent)
 vp.BackgroundTransparency=1
 vp.Position=narrow and UDim2.fromScale(.62,.01) or UDim2.fromScale(.49,.1)
 vp.Size=narrow and UDim2.fromScale(.36,.22) or UDim2.fromScale(.51,.8)
 vp.Ambient=Color3.fromHex("BBD3CD");vp.LightColor=Color3.fromHex("FFD178")
 local rig=Rig.new("Northwind",Color3.fromHex(t.gold),412)
 Rig.pose(rig,Vector3.zero,0,false,false,0);rig.model.Parent=vp
 s.cam=Instance.new("Camera",vp);s.scale=rig.scale;vp.CurrentCamera=s.cam;s.cam.FieldOfView=40
 Art.add(p,"Crest",UDim2.fromScale(.08,.085),UDim2.fromScale(.12,.105))
 ui.text(p,"FIELD NOTES    /    0.412",.23,.11,.38,.055,16,t.gold)
 ui.text(p,"BEASTBOUND",.08,.245,.84,.135,72)
 ui.text(p,"Explore 12 lakes. Meet 180 species across land, water and sky.",.085,.405,.81,.11,21,t.dim)
 if not s.ready then
  ui.text(p,"Opening your journal…",.08,.59,.82,.08,20)
  local bar=ui.box(p,.08,.72,.84,.02,t.surface)
  ui.box(bar,0,0,game:IsLoaded() and .67 or .33,1,t.gold)
  return
 end
 ui.text(p,"NEW    /    Discover species for research rewards",.08,.9,.84,.055,15,t.gold)
 local play=ui.button(p,s.returning and "Continue" or "Play",.08,.595,.84,.129,function() s.title=false;s.show(nil) end,true)
 ui.button(p,"Settings",.08,.756,.405,.118,function() s.show("Settings") end)
 ui.button(p,"Credits",.515,.756,.405,.118,function() s.show("Credits") end)
 return play
end
