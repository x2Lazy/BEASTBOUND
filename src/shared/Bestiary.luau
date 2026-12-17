local Hatch=require(script.Parent.Hatch)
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
Snowbell koi 9BD8F2 76 0 Fox streamers
Iceveil ray 73ACDE 128 1 Wolf sail
Brinetooth shark 517DC9 139 2 Bear spines
Borealisk serpent 334CB5 247 3 Bear crown
Frostgull bird 1A78A1 92 1 Wolf crest
Rimefly insect 5A758C 70 0 Fox lantern
Northwind dragon 7EA8F2 278 3 Bear spines
Tuftbuck deer 5973DE 91 1 Fox tufts
Paleclaw cat 389EC9 110 2 Wolf bands
Snowram goat 1D6EB5 125 2 Bear antlers
Pipfin koi 9BF2ED 79 0 Fox streamers
Pearlsail ray 73D2DE 131 1 Wolf sail
Reefmaw shark 51A8C9 142 2 Bear spines
Tidecoil serpent 337BB5 250 3 Bear crown
Windtern bird 1AA199 95 1 Wolf crest
Glasswing insect 5A878C 73 0 Fox lantern
Cloudbreaker dragon 7ED2F2 281 3 Bear spines
Mosslynx cat 59A3DE 94 1 Fox tufts
Shellback turtle 38C9C1 113 2 Wolf bands
Saltstag deer 1DA5B5 128 2 Bear antlers
Plumkoi koi E69BF2 82 0 Fox streamers
Lotusmantle ray DE73DB 134 1 Wolf sail
Reedjaw shark C951B2 145 2 Bear spines
Wisterwyrm serpent B53386 253 3 Bear crown
Silkswift bird 8E1AA1 98 1 Wolf crest
Dewmoth insect 8C5A8B 76 0 Fox lantern
Petalstorm dragon F27EDB 284 3 Bear spines
Fernhare rabbit DE59AD 97 1 Fox tufts
Viofox vulpine B538C9 116 2 Wolf bands
Bloomhorn deer B51DB1 131 2 Bear antlers
Honeybarb koi F2D29B 85 0 Fox streamers
Ambercape ray DEC873 137 1 Wolf sail
Goldgill shark C9C551 148 2 Bear spines
Solaconda serpent A4B533 256 3 Bear crown
Waxkite bird A16F1A 101 1 Wolf crest
Beebloom insect 8C825A 79 0 Fox lantern
Dayflare dragon F2EE7E 287 3 Bear spines
Tawnycat cat CCDE59 100 1 Fox tufts
Sandhog pig C99438 119 2 Wolf bands
Duneox bison B5961D 134 2 Bear antlers
Coalfin koi F2AB9B 88 0 Fox streamers
Cinderray ray DE9873 140 1 Wolf sail
Charjaw shark C98F51 151 2 Bear spines
Kilncoil serpent B58C33 259 3 Bear crown
Ashrook bird A1321A 104 1 Wolf crest
Pyrefly insect 8C6B5A 82 0 Fox lantern
Furnax dragon F2BA7E 290 3 Bear spines
Scorchkit vulpine DEB459 103 1 Fox tufts
Lavatoise turtle C95338 122 2 Wolf bands
Brasshorn goat B5521D 137 2 Bear antlers
Lanternkoi koi A29BF2 91 0 Fox streamers
Duskmanta ray 8E73DE 143 1 Wolf sail
Gloomfin shark 8351C9 154 2 Bear spines
Nightbraid serpent 7F33B5 262 3 Bear crown
Murkowl bird 241AA1 107 1 Wolf crest
Lumenbug insect 665A8C 85 0 Fox lantern
Eventide dragon AE7EF2 293 3 Bear spines
Shadecub stout A659DE 106 1 Fox tufts
Bogfang hound 4438C9 125 2 Wolf bands
Starhart deer 431DB5 140 2 Bear antlers
Iciclefin koi 9BBEF2 94 0 Fox streamers
Floeray ray 738CDE 146 1 Wolf sail
Hailbite shark 5158C9 157 2 Bear spines
Glacieron serpent 4033B5 265 3 Bear crown
Cresthawk bird 1A50A1 110 1 Wolf crest
Frostlace insect 5A658C 88 0 Fox lantern
Skyrime dragon 7E85F2 296 3 Bear spines
Driftskip rabbit 6759DE 109 1 Fox tufts
Frostmane hound 3872C9 128 2 Wolf bands
Tundrox deer 1D40B5 143 2 Bear antlers
Opalcarp koi C79BF2 97 0 Fox streamers
Prismsail ray BA73DE 149 1 Wolf sail
Shardbite shark B651C9 160 2 Bear spines
Quartzcoil serpent B533B5 268 3 Bear crown
Mirrorjay bird 5D1AA1 113 1 Wolf crest
Prismoth insect 7B5A8C 91 0 Fox lantern
Gemwing dragon DF7EF2 299 3 Bear spines
Gildlynx cat DE59DD 112 1 Fox tufts
Flintback turtle 8138C9 131 2 Wolf bands
Shardstag bison 831DB5 146 2 Bear antlers
Mintfin koi 9BF2BE 100 0 Fox streamers
Ripplemantle ray 73DEB0 152 1 Wolf sail
Shoalmaw shark 51C9AA 163 2 Bear spines
Ribbonwake serpent 33B5A9 271 3 Bear crown
Rainlark bird 1AA150 116 1 Wolf crest
Damselflare insect 5A8C76 94 0 Fox lantern
Nimbus dragon 7EF2D4 302 3 Bear spines
Tanglefox vulpine 59DED1 115 1 Fox tufts
Mistboar pig 38C972 134 2 Wolf bands
Rainbuck goat 1DB573 149 2 Bear antlers
Sunspot koi F2CA9B 103 0 Fox streamers
Coralray ray DEBF73 155 1 Wolf sail
Speartooth shark C9BA51 166 2 Bear spines
Saffroncoil serpent AFB533 274 3 Bear crown
Goldcrest bird A1631A 119 1 Wolf crest
Marigold insect 8C7E5A 97 0 Fox lantern
Sunvault dragon F2E47E 305 3 Bear spines
Redhare rabbit D8DE59 118 1 Fox tufts
Copperpelt cat C98738 137 2 Wolf bands
Crownram deer B5891D 152 2 Bear antlers
Rubyfin koi F29BA0 106 0 Fox streamers
Magmasail ray DE7F73 158 1 Wolf sail
Riftmaw shark C97251 169 2 Bear spines
Caldera serpent B56D33 277 3 Bear crown
Ventswift bird A11A22 122 1 Wolf crest
Torchmoth insect 8C5F5A 100 0 Fox lantern
Infernalon dragon F29E7E 308 3 Bear spines
Cinderpaw cat DE9459 121 1 Fox tufts
Basaltback turtle C93841 140 2 Wolf bands
Emberox deer B52D1D 155 2 Bear antlers
Wishkoi koi 9BA4F2 109 0 Fox streamers
Astralray ray 7B73DE 161 1 Wolf sail
Voidjaw shark 6D51C9 172 2 Bear spines
Ourostar serpent 6733B5 280 3 Bear crown
Cometail bird 1A27A1 125 1 Wolf crest
Stardust insect 5D5A8C 103 0 Fox lantern
Zenith dragon 997EF2 311 3 Bear spines
Eclipsecat cat 8F59DE 124 1 Fox tufts
Nebulisk lizard 3847C9 143 2 Wolf bands
Lunahart bison 271DB5 158 2 Bear antlers
]]
for line in catalog:gmatch("[^\n]+") do
 local t=line:split(" ")
 local id=#B.list+1
 local size=tonumber(t[4])/100
 local def={id=id,name=t[1],form=t[2],coat=Color3.fromHex(t[3]),size=size,temper=tonumber(t[5]),
  style=t[6],feature=t[7],zone=2+math.floor((id-1)/10)}
 def.route=def.zone
 if id>60 then
  local j=(id-61)%10
  def.medium=j<4 and "Water" or j<7 and "Sky" or "Shore"
  def.zone=({3,3,3,5,5,5,4,4,4,7,7,7})[def.route-7]
 end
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
 local rank=Hatch.rank(roll)
 return {rarity=B.rarities[rank],rank=rank,size=random:NextNumber(.92,1.09),shade=random:NextNumber(-.18,.21),
  pattern=random:NextInteger(1,3),mutation=random:NextInteger(1,Hatch.mutation)==1}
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
 if g.bossName then return g.bossName end
 if not g.path then return g.species end
 local prefix=g.path=="Dawn" and ({"Sun","Solar","Radiant"}) or ({"Dusk","Lunar","Eclipse"})
 return prefix[g.stage].." "..g.species
end
return B
