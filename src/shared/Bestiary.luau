-- Species, silhouette, base coat, size, disposition, combat family, distinguishing feature.
-- Order within a region controls encounter level. Keep names stable for saved companions.
local B={list={},byName={},rarities={"Common","Uncommon","Rare","Epic","Legendary","Mythic"}}
local catalog=[[
Wolf hound 657889 100 2 Wolf ruff
Fox vulpine CE6228 78 1 Fox brush
Hare rabbit B99470 65 0 Fox tuft
Badger stout 555660 76 2 Bear mask
Raccoon stout 897B72 69 1 Fox bands
Stag deer 965632 112 1 Wolf antlers
Boar pig 694438 94 2 Bear tusks
Lynx cat C79254 92 2 Wolf tufts
Bear stout 714B36 135 2 Bear round
Owl bird 988368 80 1 Fox disks
Mothwing insect BC80B9 73 0 Fox petals
Moonhare rabbit B5BCDB 70 0 Fox moon
Sylphid bird 48BAB0 85 1 Fox streamers
Mossback turtle 49785C 94 0 Bear moss
Fawn deer C78853 81 0 Fox spots
Firefly insect 416458 66 1 Fox lantern
Orchidcat cat AC659D 85 2 Wolf petals
Jadehorn deer 499780 116 2 Wolf crystal
Rootling stout 806644 95 1 Bear sprout
Glimmerdrake dragon 337D89 104 3 Wolf fins
Marmot stout 9C785D 71 0 Bear bib
Ibex goat 997B6B 94 2 Wolf horns
Snowshoe rabbit E1ECFF 84 0 Fox boots
Ptarmigan bird E0DBCF 73 0 Fox crest
Yak bison 564539 128 2 Bear mane
Eagle bird 634438 99 2 Wolf hood
Puma cat BAA08B 106 3 Wolf longtail
Frostshell turtle 64839B 103 1 Bear ice
AvalancheRam goat C5B6A3 119 2 Bear curl
Wyvern dragon 475B76 133 3 Wolf spines
Scarab insect 35768B 78 1 Bear gilded
Gecko lizard D59146 76 0 Fox eyes
Ibis bird B3AEA4 98 0 Fox bill
DesertFox vulpine D6A362 76 1 Fox radar
Caiman lizard 6E7148 115 3 Bear scutes
Jackal hound 443F49 98 2 Wolf collar
SunLion cat C89A4C 122 3 Bear mane
Gargoyle dragon 727085 108 2 Bear horns
DuneTortoise turtle B18957 106 1 Bear pyramid
Sandscale lizard B67453 94 2 Fox sail
Gazelle deer B6864F 94 0 Fox horns
Ostrich bird 3B3032 114 1 Wolf plume
Warthog pig 87614F 97 2 Bear tusks
Hyena hound B58A4B 94 3 Wolf spots
Rhino stout 737579 142 2 Bear horn
Cheetah cat DB9F41 91 2 Fox spots
Buffalo bison 533A33 131 2 Bear wide
Vulture bird 634848 87 1 Fox bald
Mantis insect 72A449 93 2 Fox blades
Thunderbird bird 38507B 122 3 Wolf crest
Pangolin stout 93685C 85 1 Bear plates
RedPanda vulpine C25F39 80 0 Fox bands
BattleRam goat 835A49 118 2 Bear curl
Sabertooth cat B86B39 125 3 Wolf fangs
Raven bird 353550 81 1 Fox plume
Ankylosaur turtle 8D583C 131 2 Bear club
Raptor lizard 4C805B 100 3 Wolf crest
Direhound hound 443B54 123 3 Wolf spines
Basilisk lizard 386458 119 3 Fox hood
Emberdrake dragon 983F38 137 3 Bear crown
]]
for line in catalog:gmatch("[^\n]+") do
 local t=line:split(" ")
 local id=#B.list+1
 local size=tonumber(t[4])/100
 local def={id=id,name=t[1],form=t[2],coat=Color3.fromHex(t[3]),size=size,temper=tonumber(t[5]),
  style=t[6],feature=t[7],zone=2+math.floor((id-1)/10)}
 def.hp=math.round(size*95)+(def.style=="Bear" and 32 or 9)
 def.speed=math.clamp(math.round(26-size*9)+(def.style=="Fox" and 2 or 0),11,22)
 def.damage=math.round(6+size*6)+def.temper
 B.list[id]=def;B.byName[def.name]=def
end
for name,v in pairs({Wolf={110,17,12},Fox={85,21,10},Bear={165,12,16}}) do
 local d=B.byName[name];d.hp=v[1];d.speed=v[2];d.damage=v[3]
end
function B.genes(g)
 local random=Random.new(g.seed)
 local roll=random:NextInteger(1,1000)
 local rank=roll<=500 and 1 or roll<=780 and 2 or roll<=920 and 3 or roll<=980 and 4 or roll<=998 and 5 or 6
 return {rarity=B.rarities[rank],rank=rank,size=random:NextNumber(.92,1.09),shade=random:NextNumber(-.18,.21),
  pattern=random:NextInteger(1,3),mutation=random:NextInteger(1,40)==1}
end
function B.prepare(g)
 local d=B.byName[g.species]
 g.genes=g.genes or B.genes(g)
 g.mastery=g.mastery or 0;g.nodes=g.nodes or {};g.points=g.points or 0
 g.stage=g.path and (g.level>=60 and 3 or g.level>=35 and 2 or 1) or 0
 g.temper=g.level<=3 and 0 or d.temper
 return g
end
function B.disposition(g)
 return ({"Gentle","Wary","Guarding","Hunter"})[(g.temper or 0)+1]
end
function B.radius(g)
 if g.level<=3 then return 0 end
 return ({0,0,10,23})[g.temper+1]
end
function B.title(g)
 if not g.path then return g.species end
 local prefix=g.path=="Dawn" and ({"Sun","Solar","Radiant"}) or ({"Dusk","Lunar","Eclipse"})
 return prefix[g.stage].." "..g.species
end
return B
