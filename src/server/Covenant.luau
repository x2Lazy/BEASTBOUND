-- Session-only formation. Only the active lead owns combat resources and XP.
local Party={}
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
