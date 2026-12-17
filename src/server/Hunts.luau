local H={}
local payouts={Wild={5,1,30},Guardian={30,4,100},Boss={100,10,180},Ranger={18,3,40},Duel={25,4,50}}
H.sites={
 [250]={zone=2,level=10,role="Hunt",species="Wolf",title="Fenroth",element="Ice",size=3.4,move="Moonfang",pos=Vector3.new(-370,0,51)},
 [251]={zone=4,level=22,role="Hunt",species="Glimmerdrake",title="Azuron",element="Fire",size=3.25,move="Azure breath",pos=Vector3.new(416,0,-277)}
}
function H.pay(s,kind,now,B)
 local g=s.r.g
 local loot=payouts[kind]
 if kind=="Duel" or kind=="Ranger" then
  local key=kind.."RewardAt"
  if (s.data[key] or 0)>now then return end
  s.data[key]=now+(kind=="Duel" and 180 or 60)
 end
 s.data.crowns=(s.data.crowns or 0)+loot[1]
 s.data.training=(s.data.training or 0)+loot[2]
 g.xp+=loot[3]
 while g.xp>=g.level*50 do
  g.xp-=g.level*50;g.level+=1;g.points+=2
  if g.level>=4 then g.juvenile=nil end
  B.prepare(g)
 end
 return {cash=loot[1],points=loot[2],xp=loot[3]}
end
function H.train(data,a)
 if type(a)~="table" or type(a.index)~="number" or a.index%1~=0 then return false end
 local g=data.creatures[a.index]
 if not g or a.seed~=g.seed then return false end
 local cost=({skill=3,speed=2,agility=2,vitality=2})[a.stat]
 if not cost or (data.training or 0)<cost then return false end
 if a.stat=="skill" then g.points+=1
 else
  if (g[a.stat] or 0)>=10 then return false end
  g[a.stat]=(g[a.stat] or 0)+1
 end
 data.training-=cost
 return true
end
return H
