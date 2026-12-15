return function(ui,p,s)
 ui.text(p,"Trail menu",.08,.09,.84,.13,42)
 ui.text(p,"The world stays live while this menu is open.",.08,.24,.84,.1,18,ui.theme.dim)
 local first=ui.button(p,"Continue",.08,.39,.84,.14,function() s.show(nil) end,true)
 ui.button(p,"Settings",.08,.56,.84,.14,function() s.show("Settings") end)
 ui.button(p,"Credits",.08,.73,.84,.14,function() s.show("Credits") end)
 return first
end
