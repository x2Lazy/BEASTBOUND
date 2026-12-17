-- Each species has a stable gesture and cadence. All impact peaks remain server timed.
local B=require(script.Parent.Bestiary)
local I={}
local forms={dragon="Sky",bird="Sky",insect="Sky",shark="Water",koi="Water",ray="Water"}
local patterns={"Hook","Vault","Underbite","Backlash","Dive","Wheel","Slam","Spiral","Rake","Feint","Stomp","Surge","Reel","Sweep","Snap"}
-- Timing landmarks for compression, reversal and aftershock.
local beats={{.14,.54,.07},{.33,.68,.15},{.22,.76,.11},{.18,.45,.13},{.38,.79,.05},{.24,.51,.19},
 {.12,.65,.17},{.31,.55,.08},{.27,.73,.18},{.16,.61,.09},{.35,.71,.13},{.2,.81,.06}}
for _,d in B.list do
 local j=(d.id-1)*73%180
 local k=j%15+1
 local n=math.floor(j/15)+1
 local medium=d.medium or forms[d.form] or "Land"
 if medium=="Shore" then medium=forms[d.form] or "Land" end
 I[d.name]={id=d.id,gesture=k,trait=n,rhythm=beats[n],signature=patterns[k].."-"..n,
  side=(n+k)%2==0 and 1 or -1,medium=medium,
  duration=medium=="Sky" and 3.15 or medium=="Water" and 2.86 or 1.76,
  pace=.82+.034*(d.id%11),weight=math.clamp(d.size,.7,1.8)}
end
return I
