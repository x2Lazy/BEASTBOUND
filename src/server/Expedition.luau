-- Server-owned collection rewards. Stable string keys survive DataStore serialization.
local E={}
local milestones={{1,15},{3,30},{6,60},{12,100},{30,250},{60,500}}
function E.refresh(data,catalog,newSpecies)
 local owned={}
 local count=0
 for _,g in ipairs(data.creatures) do
  if catalog[g.species] and not owned[g.species] then
   owned[g.species]=true
   count+=1
  end
 end
 if type(data.research)~="table" then data.research={} end
 if type(data.research.claimed)~="table" then data.research.claimed={} end
 local r=data.research
 r.rations=math.clamp(math.floor(tonumber(r.rations) or 0),0,3)
 if newSpecies then r.rations=math.min(3,r.rations+1) end
 local reward,nextGoal=0,0
 for _,m in ipairs(milestones) do
  local id="species_"..m[1]
  if count>=m[1] then
   if not r.claimed[id] then r.claimed[id]=true;reward+=m[2] end
  elseif nextGoal==0 then nextGoal=m[1] end
 end
 data.crowns=(data.crowns or 0)+reward
 r.count=count;r.nextGoal=nextGoal
 return reward
end
function E.consume(data,rank)
 local r=data.research
 if rank>=3 and r and r.rations>0 then
  r.rations-=1
  return true
 end
 return false
end
return E
