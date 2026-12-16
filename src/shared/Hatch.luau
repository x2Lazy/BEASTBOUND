-- Both rolls use the same distribution. The wild coat sets a floor.
local H={weights={500,280,140,60,18,2},mutation=40}
function H.rank(ticket)
 for rank,w in ipairs(H.weights) do
  ticket-=w
  if ticket<=0 then return rank end
 end
 error("Invalid ticket")
end
function H.reveal(g,rng,names)
 if g.hatched then return false end
 local v=g.genes
 v.rank=math.max(v.rank,H.rank(rng:NextInteger(1,1000)),g.moonlit and 3 or 1)
 v.rarity=names[v.rank]
 v.mutation=v.mutation or g.moonlit==true or rng:NextInteger(1,H.mutation)==1
 g.hatched=true
 return true
end
function H.odds(rank,moon)
 local floor=moon and 3 or 1
 if rank<floor then return 0 end
 local n=0
 for i=1,rank-1 do n+=H.weights[i] end
 return ((n+H.weights[rank])^2-(rank==floor and 0 or n^2))/10000
end
function H.mutantOdds(moon)
 return moon and 100 or (1-(1-1/H.mutation)^2)*100
end
return H
