return function(Party)
 local s={data={active=1,creatures=table.create(6,true)},party={}}
 for _,bad in {1,0,-1,1.5,math.huge,0/0,7,"2",{}} do assert(not Party.toggle(s,bad)) end
 for i=2,5 do Party.toggle(s,i) end
 Party.toggle(s,6)
 assert(#s.party==4 and not table.find(s.party,6))
 s.r=true;assert(not Party.toggle(s,3));s.r=nil
 Party.toggle(s,3);Party.toggle(s,6)
 assert(#s.party==4 and not table.find(s.party,3) and table.find(s.party,6))
 local http=game:GetService("HttpService")
 for i=1,6 do s.data.creatures[i]={species="Hare",seed=i*10} end
 assert(#Party.restore(s.data)==0)
 local copy=http:JSONDecode(http:JSONEncode(Party.snapshot(s)))
 assert(table.concat(Party.restore(copy),",")=="2,4,5,6")
 local roster=copy.creatures
 roster[2],roster[3]=roster[3],roster[2]
 assert(table.concat(Party.restore(copy),",")=="3,4,5,6")
 copy.active=4
 roster[5]=nil
 assert(table.concat(Party.restore(copy),",")=="3,6")
 copy.formation.allies[4]=copy.formation.allies[1]
 assert(table.concat(Party.restore(copy),",")=="3")
 copy.formation.allies=false
 assert(#Party.restore(copy)==0)
 s.party={}
 assert(#Party.restore(Party.snapshot(s))==0)
 local q={round=1,step=1,rank=1,limit=2,stress=0,open=4,close=12,token=7}
 local function roll(value,token,time)
  return Party.roll(q,token,time,{NextInteger=function() return value end})
 end
 assert(roll(54,7,5)==true and roll(55,7,5)==false)
 assert(roll(1,6,5)==nil and roll(1,7,3)==nil and roll(1,7,13)==nil)
 q.step=2;assert(roll(1,7,5)==nil)
 q.step=1;q.round=2;assert(Party.chance(q)==74)
 q.rank=5;q.limit=3;q.stress=1;assert(Party.chance(q)==46)
 q.round=3;assert(Party.chance(q)==100 and roll(1,7,5)==nil)
 return true
end
