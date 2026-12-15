-- Invoke in Studio with game.ReplicatedStorage.BeastboundShared and the Research module.
return function(shared,Research)
 local B=require(shared.Bestiary)
 local A=require(shared.Atlas)
 local R=require(shared.PreviewRig)
 local data={creatures={},crowns=0}
 local count={}
 assert(#B.list==180 and #A.routes==19 and A.width*A.depth==12800000)
 for i,d in ipairs(B.list) do
  assert(B.byName[d.name]==d and i==d.id and A.routes[d.route])
  if i>60 then
   local route=A.routes[d.route]
   local _,lake=A.sample(route.lakeX,route.z)
   local h,shore=A.sample(route.x,route.z)
   assert(lake<0 and shore>0 and h<1)
   count[d.medium]=(count[d.medium] or 0)+1
  end
  local rig=R.new(d.name,Color3.new(1,1,1),i)
  assert(#rig.parts>0,d.name)
  rig.model:Destroy()
  table.insert(data.creatures,{species=d.name})
 end
 assert(count.Sky==36 and count.Water==48 and count.Shore==36)
 assert(Research.refresh(data)==2455 and Research.refresh(data)==0 and data.research.count==180)
 return "180 species and 19 travel anchors passed"
end
