local T={}
local V=Vector3.new
T.orders={"Wedge","Circle","Spread","Assault"}
function T.offset(order,i,n,gap)
 if order=="Circle" then
  local a=(i-1)*2*math.pi/n
  return V(math.sin(a),0,-math.cos(a))*gap
 end
 local side=i%2==1 and -1 or 1
 local row=math.floor(i/2)
 if order=="Spread" then return V((i-(n+1)*.5)*gap*1.26,0,1+math.abs(i-(n+1)*.5)*2) end
 if order=="Assault" then return V((i-(n+1)*.5)*gap,0,-gap*(1+.22*row)) end
 if i==1 then return V(0,0,-gap*.75) end
 return V(side*row*gap*.84,0,(row-.5)*gap)
end

-- Expose only the player's current, living character to a wild encounter.
function T.avatar(p,s)
 local char=p.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or char:FindFirstChildOfClass("ForceField") then
  s.avatar=nil;return
 end
 local a=s.avatar
 if not a or a.model~=char then
  a={owner=p,model=char,hum=hum,isPlayer=true,scale=1}
  s.avatar=a
 end
 a.hp=hum.Health;a.position=root.Position-Vector3.yAxis*2.4
end
function T.available(s,e,now)
 if not s or not s.ready or s.bond or s.duel or not e or e.hp<=0 or not e.model.Parent then return false end
 if e.isPlayer then return s.avatar==e and e.hum.Health>0 end
 return now>=(e.readyAt or 0) and (s.r==e or table.find(s.allies,e)~=nil)
end
function T.nearest(w,states,radius,now,blocked)
 local best,chosen=radius,nil
 if radius<=0 then return end
 for _,s in pairs(states) do
  local function consider(e)
   if not T.available(s,e,now) then return end
   local delta=e.position-w.position
   local dist=delta.Magnitude
   if s.order=="Circle" and not e.isPlayer then dist*=.72 end
   if dist<best and delta.Magnitude<radius and (e.position-w.home).Magnitude<32 and
     not blocked(w,delta*V(1,0,1)) then best=dist;chosen=e end
  end
  consider(s.avatar);consider(s.r)
  for _,a in ipairs(s.allies) do consider(a) end
 end
 return chosen
end
local combos={FireIce="Steam burst",FireLightning="Plasma",FireNature="Wildfire",
 IceLightning="Thunder frost",IceNature="Winter bloom",LightningNature="Storm roots"}
function T.link(s,target,a,now)
 local prev=s.link
 s.link={target=target,actor=a,at=now}
 if not prev or prev.target~=target or prev.actor==a or now-prev.at>2.4 or now<(s.linkUntil or 0) then return end
 local x,y=prev.actor.g.element,a.g.element
 if x>y then x,y=y,x end
 local name=combos[x..y]
 if name then s.linkUntil=now+3.5;return name,prev.actor end
end
return T
