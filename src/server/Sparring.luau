-- Nearby players explicitly queue. Hidden simultaneous choices never leave the server.
return function(states,remote,award)
 local S={}
 local beats={Strike="Feint",Guard="Strike",Feint="Guard"}
 local function root(p,s,now)
  local r=s.r
  local part=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if part and s.ready and r and r.hp>0 and not s.bond and not s.target and
   math.max(r.combatUntil or 0,r.readyAt or 0,r.busyUntil or 0,s.danger or 0)<=now and (r.position-part.Position).Magnitude<20 then return part end
 end
 local function send(d,text)
  for i,p in ipairs(d.players) do
   local rival=d.players[3-i]
   remote:FireClient(p,"Practice",{pvp=true,name=rival.DisplayName,round=d.round,move="?",text=text,
    mine=states[p].r.g.species,pet=states[rival].r.g.species,hp=d.hp[i],rival=d.hp[3-i]})
  end
 end
 function S.finish(d,winner)
  if d.done then return end
  d.done=true
  for i,p in ipairs(d.players) do
   local s=states[p]
   if s and s.duel==d then
    s.duel=nil
    if p.Parent then
     remote:FireClient(p,"PracticeEnd",winner==i and "" or winner and "Your rival won the duel" or "Duel ended")
     if winner==i then award(p,s,"Duel",states[d.players[3-i]].r.g.species) end
    end
   end
  end
 end
 function S.valid(d,now)
  local a,b=table.unpack(d.players)
  local x=states[a] and root(a,states[a],now)
  local y=states[b] and root(b,states[b],now)
  return x and y and (x.Position-y.Position).Magnitude<=35 and now<d.timeout
 end
 function S.queue(p,s,now)
  if s.duel then return end
  if (s.queue or 0)>now then s.queue=nil;remote:FireClient(p,"Tactic","Left duel queue");return end
  local x=root(p,s,now)
  if not x then remote:FireClient(p,"Tactic","Summon your lead and leave combat first");return end
  for other,v in pairs(states) do
   if other~=p and not v.duel and (v.queue or 0)>now then
    local y=root(other,v,now)
    if y and (x.Position-y.Position).Magnitude<=30 then
     local d={pvp=true,players={p,other},round=1,hp={100,100},moves={},timeout=now+30}
     s.duel=d;v.duel=d;s.queue=nil;v.queue=nil
     send(d,"Choose in secret. Both moves resolve together.")
     return
    end
   end
  end
  s.queue=now+30
  remote:FireClient(p,"Tactic","Looking for a duel nearby for 30s • Tap Duel again to cancel")
 end
 function S.choose(p,d,a,now)
  if type(a)~="table" or a.round~=d.round then return end
  if a.action=="Leave" or not S.valid(d,now) then S.finish(d);return end
  local i=d.players[1]==p and 1 or 2
  if d.moves[i] or not beats[a.action] then return end
  d.moves[i]=a.action
  if not d.moves[1] or not d.moves[2] then return end
  for j,player in ipairs(d.players) do
   local m=states[player].r.model
   m:SetAttribute("MoveName",d.moves[j]=="Guard" and "Cast" or "Bite")
   m:SetAttribute("Windup",.3);m:SetAttribute("AttackAt",now)
   if beats[d.moves[3-j]]==d.moves[j] then
    d.hp[j]=math.max(0,d.hp[j]-34);m:SetAttribute("HitAt",now+.3)
   end
  end
  if d.hp[1]==0 or d.hp[2]==0 then S.finish(d,d.hp[1]==0 and 2 or 1);return end
  local last=d.players[1].DisplayName.." used "..d.moves[1].."   /   "..d.players[2].DisplayName.." used "..d.moves[2]
  d.round+=1;d.moves={};d.timeout=now+30
  send(d,last)
 end
 return S
end
