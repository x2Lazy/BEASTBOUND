-- Pure server logic. Call only on a trusted roster mutation or initial load.
local R={}
R.awards={{1,10},{3,20},{6,35},{12,60},{30,120},{60,240},{90,320},{120,400},{150,500},{180,750}}
function R.refresh(data)
 local book=data.research or {version=1,seen={},claimed={},count=0,rations=0}
 data.research=book
 for _,g in data.creatures do
  if not book.seen[g.species] then
   book.seen[g.species]=true
   book.count+=1
   book.rations=math.min(3,book.rations+1)
  end
 end
 local bonus=0
 for _,goal in R.awards do
  local key="species_"..goal[1]
  if book.count<goal[1] then break end
  if not book.claimed[key] then
   book.claimed[key]=true
   bonus+=goal[2]
  end
 end
 data.crowns=(data.crowns or 0)+bonus
 return bonus
end
function R.status(data)
 local b=data.research
 if not b then return end
 local info={enabled=b.enabled~=false,count=b.count,rations=b.rations}
 for _,goal in R.awards do
  if b.count<goal[1] then info.goal=goal[1];info.reward=goal[2];break end
 end
 return info
end
function R.prepare(data,rank)
 local b=data.research
 if rank>=3 and b and b.rations>0 and b.enabled~=false then
  b.rations-=1
  return 3
 end
 return 2
end
function R.accept(q,a,now)
 return q~=nil and type(a)=="table" and q.token==a.token and q.step==a.step
  and now>=q.open and now<=q.close and (a.action==1 or a.action==2 or a.action==3)
end
return R
