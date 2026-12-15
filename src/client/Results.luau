return function(ui,p,s)
 local won=s.result:match("^Victory")
 ui.text(p,won and "Victory" or "Companion resting",.08,.16,.84,.14,40,won and ui.theme.gold or ui.theme.danger)
 ui.text(p,s.result,.08,.36,.84,.12,21)
 if not won then
  ui.button(p,"Summon again",.08,.55,.84,.14,function() s.show(nil);s.remote:FireServer("Summon") end,true)
 end
 return ui.button(p,"Continue",.08,.73,.84,.14,function() s.show(nil) end,won~=nil)
end
