-- Each silhouette has its own cast. Size and species determine reach, cadence and palette.
local B=require(script.Parent.Bestiary)
local families={
 dragon={"Skyfire","Breath",17},serpent={"Undertow","Vortex",13},bison={"Solstice","Halo",7},
 goat={"Sunbreak","Halo",7},turtle={"Aegis","Halo",7},stout={"Faultline","Quake",7},
 deer={"Starfall","Rain",15},bird={"Tempest","Rain",16},insect={"Prism","Breath",14},
 ray={"Moonwake","Vortex",14},koi={"Riptide","Vortex",12},shark={"Razorwake","Dive",10},
 cat={"Nightfall","Dive",10},hound={"Fangrush","Dive",10},rabbit={"Vault","Dive",9},
 vulpine={"Wisp","Orbit",15},lizard={"Venom","Orbit",12},pig={"Rupture","Quake",7}
}
local moves={}
for _,d in ipairs(B.list) do
 local f=assert(families[d.form],d.form)
 local ranged=f[3]>=12
 moves[d.name]={name=d.name.." • "..f[1],kind=f[2],id=d.id,tint=d.coat,
  wind=(ranged and .8 or .58)+.035*(d.id%5),range=f[3]+d.id%3*.35,
  radius=math.clamp(3.2+d.size,4,7),rest=4.2+d.id%7*.28,
  role=(d.form=="koi" or d.form=="deer" or d.form=="rabbit") and "Mend" or
   d.style=="Bear" and "Ward" or ranged and "Expose" or "Strike"}
end
return moves
