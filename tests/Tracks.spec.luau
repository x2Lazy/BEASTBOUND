-- Run in a client playtest after entering an outer habitat. Keep the player still.
return function()
 local f=workspace:WaitForChild("OakheartVista")
 local function count()
  local n=0
  for _,item in f:GetChildren() do
   if item.Name=="Trail grove" then n+=1 end
  end
  return n
 end
 local player=game.Players.LocalPlayer
 local expected=player:GetAttribute("ReducedFX") and 9 or 25
 task.wait(2)
 assert(count()==expected,"Incorrect patch budget")
 task.wait(5)
 assert(count()==expected,"Grove count changed while idle")
 local s=game.ReplicatedStorage.BeastboundShared
 local icon=require(player.PlayerScripts.BeastboundClient.Portraits)
 local book=require(s.Bestiary)
 local rig=require(s.PreviewRig)
 local frame=Instance.new("Frame")
 local seen={}
 for i,d in ipairs(book.list) do
  assert(icon(frame,d),d.name)
  local offset=tostring(frame["Portrait_"..d.name].ImageRectOffset)
  assert(not seen[offset],"Duplicate artwork slot")
  seen[offset]=true
  local m=rig.new(d.name,Color3.new(1,1,1),i*211)
  assert(#m.parts>0,d.name)
  m.model:Destroy()
  if i%10==0 then task.wait() end
 end
 frame:Destroy()
 return #book.list
end
