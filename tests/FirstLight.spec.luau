return function(shared)
 local H=require(shared.Hatch)
 local C=require(shared.Config)
 local P=require(shared.Paths)
 local counts={}
 for i=1,1000 do local rank=H.rank(i);counts[rank]=(counts[rank] or 0)+1 end
 local sum=0
 for i,w in H.weights do assert(counts[i]==w);sum+=H.odds(i,false) end
 assert(math.abs(sum-100)<.0001 and H.odds(1,true)==0)
 local function wolf(seed)
  return C.Bestiary.prepare({species="Wolf",seed=seed,level=1,points=84,trait="Guardian",element="Fire",secondary="Ice"})
 end
 local a,b=wolf(13),wolf(26)
 local data={creatures={a,b}}
 local function edit(id,slot)
  return P.edit(data,slot and "Equip" or "Skill",{index=2,seed=b.seed,id=id,slot=slot})
 end
 assert(not edit("Defense14") and not edit("Defense1",1) and not edit("Bogus"))
 assert(not P.edit(data,"Skill",{index=2,seed=a.seed,id="Defense1"}))
 local count=0
 for _,d in C.Bestiary.list do
  b.species=d.name
  for _,branch in {"Offense","Defense","Mobility","Elemental","Utility","Evolution"} do
   for i=1,14 do
    local id=branch..i
    local n=P.node(b,id)
    assert(n.name and n.kind and (i==1 or P.node(b,n.requires)))
    if d==C.Bestiary.list[1] then assert(edit(id)) end
    count+=1
   end
  end
 end
 b.species="Wolf"
 assert(a.points==84 and next(a.nodes)==nil and b.points==0 and not edit("Offense1"))
 assert(not edit("Defense14",0) and edit("Defense14",2) and edit("Defense14",1))
 assert(b.slots[1]=="Defense14" and b.slots[2]=="Bolt" and a.slots==nil)
 local http=game:GetService("HttpService")
 local copy=http:JSONDecode(http:JSONEncode(data)).creatures[2]
 assert(copy.nodes.Defense14 and copy.slots[1]=="Defense14")
 assert(P.node(copy,"Defense14").name==P.node(b,"Defense14").name)
 local function fake(ticket) return {NextInteger=function(_,_,maximum) return math.min(ticket,maximum) end} end
 a.moonlit=true
 assert(H.reveal(a,fake(20),C.Bestiary.rarities) and a.genes.mutation and a.genes.rank>=3)
 assert(not H.reveal(a,fake(1000),C.Bestiary.rarities))
 assert(H.reveal(b,fake(1000),C.Bestiary.rarities) and b.genes.rank==6 and b.species=="Wolf")
 return {checked=count,odds=sum,mutation=H.mutantOdds(false),mythic=H.odds(6,false)}
end
