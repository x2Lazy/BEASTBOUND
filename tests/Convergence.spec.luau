-- Run in Studio with the Tactics, Signatures and Bestiary module tables.
return function(T,M,B)
 local combos,casts,placements=0,0,0
 local kinds={}
 for _,d in ipairs(B.list) do
  local m=M[d.name]
  assert(m.id==d.id and m.wind>0 and m.rest>m.wind and m.range>=m.radius)
  kinds[m.kind]=true
  casts+=1
 end
 assert(casts==180)
 for _,k in {"Dive","Breath","Halo","Rain","Vortex","Quake","Orbit"} do assert(kinds[k]) end
 for _,mode in T.orders do
  for count=1,5 do
   for i=1,count do
    local a=T.offset(mode,i,count,6)
    for j=1,i-1 do assert((a-T.offset(mode,j,count,6)).Magnitude>4) end
    placements+=1
   end
  end
 end
 local elements={"Fire","Ice","Nature","Lightning"}
 for i,x in elements do
  for j=i+1,4 do
   local s,t,a,b={},{},{g={element=x}},{g={element=elements[j]}}
   assert(not T.link(s,t,a,1))
   assert(not T.link(s,t,a,1.25))
   assert(T.link(s,t,b,2))
   assert(not T.link(s,t,a,2.2))
   assert(not T.link(s,t,b,7))
   assert(not T.link(s,{},a,7.2))
   combos+=1
  end
 end
 local r={position=Vector3.xAxis*5,hp=10,model={Parent=true}}
 local w={position=Vector3.zero,home=Vector3.zero}
 local s={allies={r},ready=true}
 local function find(radius,wall)
  return T.nearest(w,{s},radius,10,function() return wall end)
 end
 assert(find(10)==r and not find(0) and not find(10,true))
 s.duel=true;assert(not find(10));s.duel=nil
 s.bond=true;assert(not find(10));s.bond=nil
 r.hp=0;assert(not find(10))
 return {moves=casts,pairs=combos,slots=placements}
end
