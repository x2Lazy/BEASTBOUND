-- Persist roster identities only. Summoned models, combat and cooldowns stay local to this server.
local Party={}
function Party.snapshot(s)
 local data=table.clone(s.data)
 local allies={}
 for slot,index in ipairs(s.party) do
  if slot>4 then break end
  local g=data.creatures[index]
  if g and index~=data.active then
   table.insert(allies,{index=index,seed=g.seed,species=g.species})
  end
 end
 data.formation={version=1,allies=allies}
 return data
end

function Party.restore(data)
 local saved=data.formation
 local party={}
 if type(saved)~="table" or saved.version~=1 or type(saved.allies)~="table" then return party end
 local used={[data.active]=true}
 for slot=1,4 do
  local ref=saved.allies[slot]
  if type(ref)~="table" or type(ref.seed)~="number" or type(ref.species)~="string" then continue end
  local function matches(g)
   return g and g.seed==ref.seed and g.species==ref.species
  end
  local index=ref.index
  if type(index)~="number" or index%1~=0 or not matches(data.creatures[index]) then
   index=nil
   for i,g in ipairs(data.creatures) do
    if matches(g) then index=i;break end
   end
  end
  if index and not used[index] then
   used[index]=true
   table.insert(party,index)
  end
 end
 return party
end

function Party.toggle(s,index)
 local party=s.party
 if s.r or type(index)~="number" or index%1~=0 or index==s.data.active or not s.data.creatures[index] then return end
 local slot=table.find(party,index)
 if slot then table.remove(party,slot);return "Removed from formation" end
 if #party>=4 then return "Formation full  •  Remove a companion first" end
 table.insert(party,index)
 return "Formation  •  "..(#party+1).." / 5"
end
function Party.offset(slot)
 local row=math.ceil(slot/2)
 return Vector3.new((slot%2==0 and 1 or -1)*(row*3+2),0,row*4+3)
end
function Party.chance(q)
 -- No roll is required after the third correct round.
 if q.round>=3 then return 100 end
 return math.clamp(61-7*q.rank+20*(q.round-1)-8*q.stress+(q.limit==3 and 8 or 0),12,92)
end
function Party.roll(q,token,now,rng)
 if not q or q.token~=token or q.step~=1 or q.round>=3 or now<q.open or now>q.close then return nil end
 return rng:NextInteger(1,100)<=Party.chance(q)
end
return Party
