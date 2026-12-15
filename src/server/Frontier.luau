-- Stable encounter slots 130..249. A distant lake sleeps until someone returns.
local shared=game.ReplicatedStorage.BeastboundShared
local B=require(shared.Bestiary)
local A=require(shared.Atlas)
local Kingdom=require(shared.Kingdom)
local F={}
local V=Vector3.new
local awake={}
local nextScan=0
function F.event(i)
 local d=B.list[i-69]
 if not d or not awake[d.route] then return end
 local v=A.routes[d.route]
 local j=(i-130)%10
 local side=math.sign(v.x)
 local pos
 if j<4 then
  local theta=(j-1.5)*.4
  pos=V(v.lakeX-side*111*math.cos(theta),-4,v.z+111*math.sin(theta))
 else
  pos=V(v.x+side*(j<7 and 32 or 62),0,v.z+((j-4)%3-1)*18)
 end
 return {role=d.medium,pos=pos,zone=d.zone,level=v.min+j,species=d.name}
end
function F.tick(states,wild,spawnWild,now)
 if now<nextScan then return end
 nextScan=now+.65
 for id=8,19 do
  local v=A.routes[id]
  local center=V(v.lakeX,0,v.z)
  local near=false
  for p,s in pairs(states) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and s.ready and (root.Position-center).Magnitude<(awake[id] and 385 or 294) then near=true;break end
  end
  local first=130+(id-8)*10
  if near and not awake[id] then
   awake[id]=true
   for i=first,first+9 do spawnWild(i) end
  elseif awake[id] and not near then
   local busy=false
   for i=first,first+9 do
    local w=wild[i]
    if w and (w.bondOwner or w.enemy or w.claimed or w.reserved) then busy=true;break end
   end
   if not busy then
    awake[id]=nil
    for i=first,first+9 do
     local w=wild[i]
     if w then w.hp=0;w.model:Destroy();wild[i]=nil end
    end
   end
  end
 end
end
function F.advance(r,step,dt,now)
 local p=r.position+step
 if r.role=="Water" then
  local v=A.routes[B.byName[r.g.species].route]
  local center=V(v.lakeX,-4,v.z)
  local dir=(p-center)*V(1,0,1)
  return center+(dir.Magnitude>120 and dir.Unit*120 or dir)
 end
 local floor=Kingdom.height(p.X,p.Z)
 local height=(r.enemy or r.claimed) and .35 or (r.altitude or 5)+math.noise(now*.38,r.index+.4)*1.5
 return V(p.X,r.position.Y+(floor+height-r.position.Y)*(1-math.exp(-4*dt)),p.Z)
end
return F
