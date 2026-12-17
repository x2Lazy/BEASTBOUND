return function(shared,server,client)
 local b=require(shared.Bestiary)
 local styles=require(shared.Instinct)
 local moves=require(shared.Signatures)
 local sample=require(client.PerformancePose)
 local h=require(server.Hunts)
 local hatch=require(shared.Hatch)
 local techniques=require(server.Techniques)
 local seen={}
 local tally={Land=0,Sky=0,Water=0,hits=0,poses=0}
 local function flat(v) return v*Vector3.new(1,0,1) end
 local function clear() return false end
 local function hit(_,_,_,damage) assert(damage>0);tally.hits+=1 end
 local function heal(_,_,n) assert(n>0) end
 local m=Instance.new("Model")
 local target={hp=60,max=100,position=Vector3.zAxis*5,model=m}
 assert(#b.list==180)
 for _,d in b.list do
  local a=styles[d.name]
  assert(not seen[a.signature]);seen[a.signature]=true
  tally[a.medium]+=1
  local k=moves[d.name]
  m.Name=d.name
  local r={cf=CFrame.new(),scale=d.size,style=a,g={species=d.name},position=Vector3.zero,model=m,hp=100,energy=30}
  local s={r=r,target=target}
  techniques.strike(nil,s,r,target,10,nil,hit,heal,{target},clear,flat)
  s.bond=true
  for f=0,132,3 do
   local p=sample(r,m,k.wind*f/96,k.wind,k.kind,0,nil,5,Vector3.new(0,0,-13))
   assert(p.root.Position.Magnitude<100)
   tally.poses+=1
  end
 end
 local data={creatures={{seed=23,points=0}},training=5}
 assert(h.train(data,{index=1,seed=23,stat="agility"}))
 assert(h.train(data,{index=1,seed=23,stat="skill"}))
 assert(not h.train(data,{index=1,seed=23,stat="speed"}))
 assert(data.training==0 and data.creatures[1].points==1)
 for _,moon in {true,false} do
  local sum=0
  for rank=1,6 do sum+=hatch.odds(rank,moon) end
  assert(math.abs(sum-100)<.001)
 end
 task.wait(.4)
 assert(tally.hits==180)
 m:Destroy()
 return tally
end
