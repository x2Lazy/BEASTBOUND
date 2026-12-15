-- Invoke with the server's Research module. No services or network needed.
return function(R)
 local d={creatures={},crowns=7}
 assert(R.refresh(d)==0 and d.research.count==0)
 for _,n in {"Fox","Fox","Wolf","Stag","Hare","Owl","Bear"} do table.insert(d.creatures,{species=n}) end
 assert(R.refresh(d)==65 and d.crowns==72 and d.research.count==6)
 assert(R.refresh(d)==0 and d.crowns==72)
 assert(d.research.rations==3)
 assert(R.prepare(d,2)==2 and d.research.rations==3)
 for _=1,3 do assert(R.prepare(d,3)==3) end
 assert(R.prepare(d,5)==2 and R.refresh(d)==0 and d.research.rations==0)
 table.insert(d.creatures,{species="Fox"})
 assert(R.refresh(d)==0 and d.research.rations==0)
 local q={token=91,step=2,open=1,close=4}
 local a={token=91,step=2,action=3}
 assert(R.accept(q,a,2))
 assert(not R.accept(q,a,4.01) and not R.accept(q,a,0))
 a.action=0/0;assert(not R.accept(q,a,2))
 a.action=1;a.token=90;assert(not R.accept(q,a,2))
 a.token=91;a.step=1;assert(not R.accept(q,a,2))
 return "research checks passed"
end
