# BEASTBOUND v0.411 inventory

Baseline e3b75b78dc59ff67772aecf25e2e296e58776642. Restore with git archive into a separate folder. Rojo maps src/client to StarterPlayerScripts, src/shared to ReplicatedStorage and src/server to ServerScriptService. The place builds its world at runtime. This audit covers the repository, excluding third-party plugins and platform CoreGui.

## Screens and owning scripts

- src/client/Main.client.luau — BeastboundHUD · vitals, energy, active companion, slot cooldowns, objective tracking, notifications, attack warning, roster and inspection, power tree and loadout, field guide and evolution, bonding trial, ranger dialogue and duels, market

- src/client/Skytrail.luau — welcome, help, loading and Pack with charm equipment

- src/client/Atlas.client.luau — VerdantAtlas minimap, regional detail, travel, gates, pins and effects

- src/client/Visuals.client.luau — combat numbers, health and world markers

- src/client/Weather.client.luau — regional effects

- src/client/Artwork.luau — ForgeGUI image decoder

- src/client/ForgeIcons.luau — legacy charm fallback

- src/client/Cartography.luau — terrain map raster

- src/client/Relief.luau — relief overlays

## World, models and audio

Zone, anchor X/Z, music and ambience IDs in src/shared/Atlas.luau. Audio.client routes AudioPlayers to the local output. No local audio recordings in the baseline.

- `{name="Oakheart Village",short="Oakheart",x=0,z=0,level="Sanctuary",music=1839906422,amb=9112835056,color=0xA89556},`

- `{name="Timberwood Forest",short="Timberwood",x=-362,z=12,level="1 – 10",music=1840201434,amb=9116971178,color=0x396F52},`

- `{name="Whispering Grove",short="Whispering",x=-325,z=-324,level="10 – 20",music=1837211641,amb=9119647207,color=0x32847F},`

- `{name="Stonepeak Mountains",short="Stonepeak",x=406,z=-314,level="15 – 30",music=1839900676,amb=9112832288,color=0x889AA6},`

- `{name="Ancient Ruins",short="Ruins",x=-284,z=347,level="20 – 35",music=1840493444,amb=9112781689,color=0x917158},`

- `{name="The Wildlands",short="Wildlands",x=490,z=28,level="30 – 45",music=1845205138,amb=9112777914,color=0x97763C},`

- `{name="Battleground",short="Arena",x=400,z=400,level="Arena",music=1837301451,amb=9119562843,color=0x985857},`

- `A.landmarks={"Oakheart Mill","Briar Lookout","Moon Gate","Frost Needles","Sun Court","Ochre Arch","Ember Gate"}`

- `{name="Lantern Green",x=-39,z=88,tint="E3A154",family="Hare",hunter="Wolf"},`

- `{name="Briar Rest",x=-312,z=74,tint="9FC65A",family="Stag",hunter="Lynx"},`

- `{name="Mothlight",x=-395,z=-254,tint="68E2C5",family="Fawn",hunter="Glimmerdrake"},`

- `{name="Cloudbreak",x=360,z=-248,tint="92CCFA",family="Ibex",hunter="Puma"},`

- `{name="Ochre Well",x=-223,z=294,tint="F59F62",family="Gecko",hunter="Caiman"},`

- `{name="Ambergrass",x=438,z=94,tint="F5CB57",family="Gazelle",hunter="Hyena"},`

- `{name="Cinder Watch",x=500,z=405,tint="DD738A",family="RedPanda",hunter="Direhound"},`

### Short cues in src/shared/AudioConfig.luau

- Fire 9114446852 — nearby elemental effect

- Ice 9125610574 — nearby elemental effect

- Lightning 9114277757 — nearby elemental effect

- Nature 9116146300 — nearby elemental effect

- Wolf 9120788137 — warning and skill vocal

- Bear 9114628818 — warning and skill vocal

- Fox 9120788992 — warning and skill vocal

- Hit 9118612665 — combat damage

- Chime 9116395089 — successful bond, local rhythm cue, heal and finish

- Click 9119717523 — failed bond, step and button

- Ambience 9112835056 — village ambience duplicate

- src/client/Audio.client.luau — rain 9112857056. Weather attribute gates the loop.

## Creature forms

art/Wildlife.blend → src/shared/Voxels.luau and Motion.luau. Bestiary rows give species, body, coat hex, relative scale, hostility, combat family and feature. Rig and PreviewRig consume the forms.

```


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


```

## Runtime kit index

Named geometry calls and model factories. Repeated instances share an entry. Dynamic names resolve from the zone and species tables.

- src/client/Facets.luau — Sky ferry, build, face, shape, color, rock, log, F.make, F.place, F.oak, F.garden, F.balloon, F.ridge

- src/client/Main.client.luau — +, Fit, Home, −, send, style, frame, label, button, active, slots, edge, caption, meter, updateHud, notify, drawIcon, slotText, fit, updateSlots, field, drawJournal, focus, animateJournal, constellation, render, chip, fit, resize, polar, ring, line, locate, inside, listen, guide, flip, toggle, layout, answer, showBond, trial, menus, trail, warnPlayer, closeTalk, badge, ranger, market

- src/server/Ecology.luau — flat, dist, point, night, E.spawn, E.start, free, act, describe, needs, daily, hunt, api.tick, api.move

- src/server/FieldSites.luau — Bedroll, Binding, Canvas, Canvas seam, Crystal seam, Fallen masonry, Guy rope, Keystone, Log seat, Peg, Pillow, Platform, Pole, Reeds, Ridge, Rush, Store, Supply post, Survey_, Trail marker, Trail ribbon, build, make, orb, at

- src/server/Guild.luau — journal, report, train, Guild.start, api.status, api.record, api.dialog, friends, meet, spar, roll, api.tick, social, api.routine

- src/server/KingdomLife.luau — Altar, Bed, Capital, Column, Counter, Edging, Fallen stone, Hay bale, Heart, Hearth, Inlay, Nameplate, Pillow, Porch, Post, Processional tile, Rail, Rear, Roof, Rune, Sanctum, Shelf, Shrine, Stock, Temple seal, Trim, Vault, Wall, K.build, part, interact, sign, at, chamber, door

- src/server/Landmarks.luau — Axle, Band, Bastion, Beam, Canopy, Capital, Crest, Door, Ember, Fluted pillar, Frost, Handrail, Hem, Lintel, Lookout, Lunar pearl, Mill, Moonstone, Ochre stratum, Railing, Redwood, Sail, Shingles, Silk, Solar seal, Spire, Standard, Window, Wisp, build, block, beam, arch, pennant

- src/server/Landscape.luau — Bark, Basalt, Beacon, Blueveil, Blueveil Pool, Boulder, Brass, Bridge deck, Bridge light, Bridge pier, Bridge rail, Cache_, Cascade, Cavern crystal, Crest, Foam, Foliage, Footbridge post, Grove footbridge, Latch, Mushroom, Obelisk, Outcrop, Spray, Stem, Upper pool, Vault floor, Waystone_, Wet stone, Whitewater, sculpt, L.build, part, nearFeature

- src/server/Main.server.luau — refreshFilter, ground, gene, stat, maxhp, make, sync, clear, save, setup, refreshPlate, label, spawnWild, fx, nearest, feedback, heal, receiveHit, hurt, cast, release, signalRound, miss, checkBond, tame, respond, unlocked, atlasState, discover, travel, react, flat, blocked, move, route, animate, stalk, companion, roam, wildStep, weather, transition

- src/server/Market.luau — eligible, prompt, Market.mount, Market.buy, reply

- src/server/Rangers.luau — rootOf, flat, actor, add, say, available, Rangers.start, walk, drop, adopt, talk, show, api.finish, round, damage, api.command, alarm, api.react, think, api.step

- src/server/Rig.luau — authoritative creature assembly

- src/server/World.luau — Amber glass, Ancient arena pillar, Arch beam, Arch crest, Arena floor, Banner, Border ridge, Broken colonnade, Canopy, Chimney, Compass inlay, Corner beam, Cross brace, Crossbar, Curb, Distant ridge, Fence rail, Fern, Festoon, Frame, Frostfall portal, Gable, Gable trim, Gate footing, Glazed tile, Gold hem, Harvest, Kingdom road, Lantern cap, Lantern post, Lintel, Lit window, Marigold, Market canopy, Market pole, Moss cap, Mullion, Oak, Oak brace, Oakheart gate, Pennant, Porch awning, Post, Produce stall, Roof, Shutter, Snow line, Spirit crystal, Timber, Valance, Wildflower, Window, Window box, Window trim, W.build, p, room, detail, lamp, tree, outsideCamp, disc

## Source inventory

Kingdom.blend contains the previous landscape study. BEASTBOUND-forms.blend is the earlier character set. Charms, Icons and Valley are legacy artwork. Kingdom and Fieldplate are review renders. JS files rebuild prior Figma layouts. Swift packs raster sheets. Python builds kit, plates and forms.

|Path|Bytes|
|---|---:|
|src/client/Artwork.luau|2479|
|src/client/Atlas.client.luau|16102|
|src/client/Audio.client.luau|3304|
|src/client/Cartography.luau|2234|
|src/client/Choreography.luau|1296|
|src/client/Facets.luau|5128|
|src/client/ForgeIcons.luau|1528|
|src/client/Main.client.luau|50042|
|src/client/Relief.luau|1511|
|src/client/Scenery.client.luau|4143|
|src/client/Sheet.luau|63986|
|src/client/Skytrail.luau|9127|
|src/client/Symbols.luau|301066|
|src/client/Trinkets.luau|273078|
|src/client/Valley0.luau|373258|
|src/client/Valley1.luau|373258|
|src/client/Valley2.luau|373258|
|src/client/Visuals.client.luau|19430|
|src/client/Weather.client.luau|3669|
|src/server/Ecology.luau|6949|
|src/server/FieldSites.luau|4487|
|src/server/Guild.luau|11202|
|src/server/KingdomLife.luau|6421|
|src/server/Landmarks.luau|4656|
|src/server/Landscape.luau|10222|
|src/server/Main.server.luau|39797|
|src/server/Market.luau|4426|
|src/server/Rangers.luau|16845|
|src/server/Rig.luau|113|
|src/server/World.luau|11713|
|src/shared/Atlas.luau|2974|
|src/shared/AudioConfig.luau|287|
|src/shared/Bestiary.luau|4208|
|src/shared/Carving.luau|1631|
|src/shared/Charms.luau|1148|
|src/shared/Config.luau|8821|
|src/shared/Filigree.luau|2117|
|src/shared/FormProfiles.luau|10194|
|src/shared/Kingdom.luau|115588|
|src/shared/Motion.luau|3891|
|src/shared/PreviewRig.luau|7978|
|src/shared/Voxels.luau|442669|
|art/BEASTBOUND-forms.blend|171181|
|art/Charms.png|1131693|
|art/Fieldplate.png|1549987|
|art/Icons.png|1307813|
|art/Kingdom.blend|1564455|
|art/Kingdom.png|1604064|
|art/Valley.png|1664608|
|art/Wildlife.blend|1314038|
|art/atlas_plate.py|1189|
|art/build_creatures.py|3702|
|art/encode.swift|1128|
|art/expedition.py|17375|
|art/kingdom.py|8244|
|art/oakheart.figma.js|2762|
|art/pack.swift|1296|
|art/plate.py|1850|
|art/skytrail.figma.js|1926|

## Module responsibilities and integration seams
All paths below are relative to src. Changes after e3b75b7 are tracked in the changelog. Runtime scripts are suffixed .client or .server. Modules are Luau unless stated otherwise.

- client/Main.client — input, notifications, roster, HUD, loadout and modal state. Receives BeastboundCommand from server/Main.server.
- client/Visuals.client — combat number feedback, elemental effects, animated creature previews in the world, camera-distance checks. client/Choreography interpolates shared/Motion.
- client/Weather.client — rain emitter, meadow grass and meteor showers. client/Scenery.client instantiates reusable garden, tree, spire and balloon geometry from client/Facets. Server weather owns the state.
- client/Atlas.client — overlays, active camp selection and travel. client/Cartography and client/Relief draw land and overlays from shared/Atlas and shared/Kingdom.
- client/Skytrail — entry and equipment. client/Artwork reads client/Symbols, Trinkets and Valley0–2. ForgeIcons and Sheet implement the old alternate paths. shared/Charms models Trail Bell, Sun Crest and Star Prism. shared/Filigree decorates panels and plates.
- client/Audio.client — effects and two pairs of crossfading regional players. shared/AudioConfig owns short cues.
- server/Main.server — spawn, session lock, command dispatch, combat, ability resolution, taming, XP and saves. server/Rig controls the authoritative creature representation. shared/PreviewRig, FormProfiles, Voxels and Carving cover appearance, silhouettes and assembly. shared/Config holds reactions, skills, elements, traits and type multipliers. shared/Bestiary provides stats and temperaments.
- server/Ecology — spawn and behavior context. server/Rangers and Guild — autonomous trainers, social actions and training. server/Market — purchase rules. server/FieldSites — camp interactions. server/KingdomLife — settlement functions, temples and guardians.
- server/World — world composition and lighting. server/Landscape — voxel terrain, water, bridges, plants and waystones. server/Landmarks — site geometry. shared/Atlas supplies routes, points of interest and region membership. shared/Kingdom contains baked height samples, details and archive geometry.

## Item and VFX definitions
The following source records retain their original keys. Reference them when changing replication, cost, cooldown and presentation. Inspect runtime variations separately.

### src/server/Market.luau

```luau
7 local function eligible(p,s,part)
14 local function prompt(part,title,action,callback)
26    if eligible(p,s,stall) then sync(p,s);remote:FireClient(p,"Market","Trade crowns for companion supplies.") end
68    d.crowns=(d.crowns or 0)+reward
69    sync(p,s,("Ranger contract   •   %d / 7 seals   •   +%d crowns"):format(count,reward))
73 function Market.buy(p,s,item,maxhp,sync,remote)
74  if item~="Manual" and item~="Feast" then return end
75  local function reply(msg) remote:FireClient(p,"Market",msg) end
83  local cost=item=="Manual" and 60 or 12
84  if (d.crowns or 0)<cost then reply("Earn more crowns from gates, battles or quests.");return end
85  if item=="Feast" then
88   if r.hp>=maxhp(g) and r.energy>=100 then reply("Already rested. No crowns spent.");return end
93  d.crowns-=cost
95  reply(item=="Manual" and g.species.." gained one skill point." or g.species.." is fully rested.")
```

### src/shared/Config.luau

```luau
3  Dodge={key="Z",cost=12,cd=3.2,window=.52},
4  Guard={key="C",cost=15,cd=5,window=1.85},
5  Counter={key="V",cost=10,cd=4,window=.59},
6  Ultimate={key="U",cost=0,cd=14,window=.95},
8 C.Advantage={Fire="Nature",Nature="Lightning",Lightning="Ice",Ice="Fire"}
12 C.Elements={"Fire","Ice","Lightning","Nature"}
13 C.Colors={Fire=Color3.fromRGB(255,110,45),Ice=Color3.fromRGB(100,210,255),Lightning=Color3.fromRGB(255,220,70),Nature=Color3.fromRGB(100,235,130)}
17 C.Powers={Bolt={cost=15,cd=4,range=35,damage=24},Burst={cost=25,cd=8,range=12,damage=34},Mend={cost=30,cd=12,range=0,damage=0},Rush={cost=20,cd=6,range=24,damage=20}}
19 C.Nodes.Offense1={branch="Offense",tier=1,requires=nil,name="Rending Bite",kind="bleed",cost=14,cd=5,range=28,damage=15}
20 C.Nodes.Offense2={branch="Offense",tier=2,requires="Offense1",name="Crushing Fang",kind="strike",cost=16,cd=6,range=28,damage=18}
21 C.Nodes.Offense3={branch="Offense",tier=3,requires="Offense2",name="Twin Fang",kind="double",cost=18,cd=7,range=28,damage=21}
22 C.Nodes.Offense4={branch="Offense",tier=4,requires="Offense3",name="Execution",kind="execute",cost=20,cd=8,range=28,damage=24}
23 C.Nodes.Offense5={branch="Offense",tier=5,requires="Offense4",name="Sundering Claw",kind="expose",cost=22,cd=9,range=28,damage=27}
24 C.Nodes.Offense6={branch="Offense",tier=6,requires="Offense5",name="Blood Hunt",kind="drain",cost=24,cd=10,range=28,damage=30}
25 C.Nodes.Offense7={branch="Offense",tier=7,requires="Offense6",name="Predator Roar",kind="weaken",cost=26,cd=11,range=28,damage=33}
26 C.Nodes.Offense8={branch="Offense",tier=8,requires="Offense7",name="Savage Circle",kind="area",cost=28,cd=12,range=12,damage=36}
27 C.Nodes.Offense9={branch="Offense",tier=9,requires="Offense8",name="Ambush",kind="dash",cost=30,cd=13,range=28,damage=39}
28 C.Nodes.Offense10={branch="Offense",tier=10,requires="Offense9",name="Apex Strike",kind="execute",cost=32,cd=14,range=28,damage=42}
29 C.Nodes.Defense1={branch="Defense",tier=1,requires=nil,name="Stone Guard",kind="shield",cost=14,cd=5,range=28,damage=15}
30 C.Nodes.Defense2={branch="Defense",tier=2,requires="Defense1",name="Renewal",kind="heal",cost=16,cd=6,range=28,damage=18}
31 C.Nodes.Defense3={branch="Defense",tier=3,requires="Defense2",name="Iron Pulse",kind="area",cost=18,cd=7,range=12,damage=21}
32 C.Nodes.Defense4={branch="Defense",tier=4,requires="Defense3",name="Thorn Guard",kind="reflect",cost=20,cd=8,range=28,damage=24}
33 C.Nodes.Defense5={branch="Defense",tier=5,requires="Defense4",name="Fortify",kind="shield",cost=22,cd=9,range=28,damage=27}
34 C.Nodes.Defense6={branch="Defense",tier=6,requires="Defense5",name="Purify",kind="cleanse",cost=24,cd=10,range=28,damage=30}
35 C.Nodes.Defense7={branch="Defense",tier=7,requires="Defense6",name="Last Stand",kind="heal",cost=26,cd=11,range=28,damage=33}
36 C.Nodes.Defense8={branch="Defense",tier=8,requires="Defense7",name="Guardian Roar",kind="weaken",cost=28,cd=12,range=28,damage=36}
37 C.Nodes.Defense9={branch="Defense",tier=9,requires="Defense8",name="Counter Fang",kind="reflect",cost=30,cd=13,range=28,damage=39}
38 C.Nodes.Defense10={branch="Defense",tier=10,requires="Defense9",name="Citadel",kind="shield",cost=32,cd=14,range=28,damage=42}
39 C.Nodes.Mobility1={branch="Mobility",tier=1,requires=nil,name="Quickstep",kind="dash",cost=14,cd=5,range=28,damage=15}
40 C.Nodes.Mobility2={branch="Mobility",tier=2,requires="Mobility1",name="Frost Snare",kind="slow",cost=16,cd=6,range=28,damage=18}
41 C.Nodes.Mobility3={branch="Mobility",tier=3,requires="Mobility2",name="Pounce",kind="dash",cost=18,cd=7,range=28,damage=21}
42 C.Nodes.Mobility4={branch="Mobility",tier=4,requires="Mobility3",name="Wind Retreat",kind="retreat",cost=20,cd=8,range=28,damage=24}
43 C.Nodes.Mobility5={branch="Mobility",tier=5,requires="Mobility4",name="Flash Fang",kind="double",cost=22,cd=9,range=28,damage=27}
44 C.Nodes.Mobility6={branch="Mobility",tier=6,requires="Mobility5",name="Tripwire",kind="slow",cost=24,cd=10,range=28,damage=30}
45 C.Nodes.Mobility7={branch="Mobility",tier=7,requires="Mobility6",name="Slipstream",kind="haste",cost=26,cd=11,range=28,damage=33}
46 C.Nodes.Mobility8={branch="Mobility",tier=8,requires="Mobility7",name="Blink Strike",kind="dash",cost=28,cd=12,range=28,damage=36}
47 C.Nodes.Mobility9={branch="Mobility",tier=9,requires="Mobility8",name="Gale Circle",kind="area",cost=30,cd=13,range=12,damage=39}
48 C.Nodes.Mobility10={branch="Mobility",tier=10,requires="Mobility9",name="Phantom Rush",kind="dash",cost=32,cd=14,range=28,damage=42}
49 C.Nodes.Elemental1={branch="Elemental",tier=1,requires=nil,name="Ember Lance",kind="burn",cost=14,cd=5,range=28,damage=15}
50 C.Nodes.Elemental2={branch="Elemental",tier=2,requires="Elemental1",name="Glacial Lock",kind="slow",cost=16,cd=6,range=28,damage=18}
51 C.Nodes.Elemental3={branch="Elemental",tier=3,requires="Elemental2",name="Arc Chain",kind="area",cost=18,cd=7,range=12,damage=21}
52 C.Nodes.Elemental4={branch="Elemental",tier=4,requires="Elemental3",name="Briar Fang",kind="bleed",cost=20,cd=8,range=28,damage=24}
53 C.Nodes.Elemental5={branch="Elemental",tier=5,requires="Elemental4",name="Steam Veil",kind="weaken",cost=22,cd=9,range=28,damage=27}
54 C.Nodes.Elemental6={branch="Elemental",tier=6,requires="Elemental5",name="Wildfire",kind="burn",cost=24,cd=10,range=28,damage=30}
55 C.Nodes.Elemental7={branch="Elemental",tier=7,requires="Elemental6",name="Thunder Frost",kind="slow",cost=26,cd=11,range=28,damage=33}
56 C.Nodes.Elemental8={branch="Elemental",tier=8,requires="Elemental7",name="Storm Bloom",kind="drain",cost=28,cd=12,range=28,damage=36}
57 C.Nodes.Elemental9={branch="Elemental",tier=9,requires="Elemental8",name="Crystal Storm",kind="area",cost=30,cd=13,range=12,damage=39}
58 C.Nodes.Elemental10={branch="Elemental",tier=10,requires="Elemental9",name="Elemental Convergence",kind="hybrid",cost=32,cd=14,range=28,damage=42}
59 C.Nodes.Utility1={branch="Utility",tier=1,requires=nil,name="Spirit Mend",kind="heal",cost=14,cd=5,range=28,damage=15}
60 C.Nodes.Utility2={branch="Utility",tier=2,requires="Utility1",name="Energy Well",kind="energy",cost=16,cd=6,range=28,damage=18}
61 C.Nodes.Utility3={branch="Utility",tier=3,requires="Utility2",name="Dispel",kind="cleanse",cost=18,cd=7,range=28,damage=21}
62 C.Nodes.Utility4={branch="Utility",tier=4,requires="Utility3",name="Siphon",kind="drain",cost=20,cd=8,range=28,damage=24}
63 C.Nodes.Utility5={branch="Utility",tier=5,requires="Utility4",name="Binding Roots",kind="slow",cost=22,cd=9,range=28,damage=27}
64 C.Nodes.Utility6={branch="Utility",tier=6,requires="Utility5",name="War Cry",kind="haste",cost=24,cd=10,range=28,damage=30}
65 C.Nodes.Utility7={branch="Utility",tier=7,requires="Utility6",name="Fracture",kind="expose",cost=26,cd=11,range=28,damage=33}
66 C.Nodes.Utility8={branch="Utility",tier=8,requires="Utility7",name="Second Wind",kind="energy",cost=28,cd=12,range=28,damage=36}
67 C.Nodes.Utility9={branch="Utility",tier=9,requires="Utility8",name="Life Exchange",kind="drain",cost=30,cd=13,range=28,damage=39}
68 C.Nodes.Utility10={branch="Utility",tier=10,requires="Utility9",name="Sanctuary",kind="heal",cost=32,cd=14,range=28,damage=42}
69 C.Nodes.Evolution1={branch="Evolution",tier=1,requires=nil,name="Awakened Fang",kind="strike",cost=14,cd=5,range=28,damage=15}
70 C.Nodes.Evolution2={branch="Evolution",tier=2,requires="Evolution1",name="Primal Hide",kind="shield",cost=16,cd=6,range=28,damage=18}
71 C.Nodes.Evolution3={branch="Evolution",tier=3,requires="Evolution2",name="Ancient Roar",kind="weaken",cost=18,cd=7,range=28,damage=21}
72 C.Nodes.Evolution4={branch="Evolution",tier=4,requires="Evolution3",name="Spectral Hunt",kind="dash",cost=20,cd=8,range=28,damage=24}
73 C.Nodes.Evolution5={branch="Evolution",tier=5,requires="Evolution4",name="Titan Pulse",kind="area",cost=22,cd=9,range=12,damage=27}
74 C.Nodes.Evolution6={branch="Evolution",tier=6,requires="Evolution5",name="Phoenix Heart",kind="heal",cost=24,cd=10,range=28,damage=30}
75 C.Nodes.Evolution7={branch="Evolution",tier=7,requires="Evolution6",name="Primal Surge",kind="haste",cost=26,cd=11,range=28,damage=33}
76 C.Nodes.Evolution8={branch="Evolution",tier=8,requires="Evolution7",name="Eclipse Bite",kind="drain",cost=28,cd=12,range=28,damage=36}
77 C.Nodes.Evolution9={branch="Evolution",tier=9,requires="Evolution8",name="Cataclysm",kind="area",cost=30,cd=13,range=12,damage=39}
78 C.Nodes.Evolution10={branch="Evolution",tier=10,requires="Evolution9",name="Ascendant Wrath",kind="hybrid",cost=32,cd=14,range=28,damage=42}
```

### src/client/Visuals.client.luau

```luau
8 local light=game.Players.LocalPlayer:GetAttribute("ReducedFX")==true
12 local function drop(r)
18 local function rank(camera)
20  local radius=light and 24 or 48
32  for i=1,math.min(light and 2 or 6,#candidates) do candidates[i].want=true end
35 local frameCost=1/60
37 local originalShadows=game.Lighting.GlobalShadows
39  light=player:GetAttribute("ReducedFX")==true
40  game.Lighting.GlobalShadows=not light and originalShadows
42 local function register(m)
46  local function add(p) if p:IsA("BasePart") and p:GetAttribute("Rest") then if r.full or r.hidden then p.LocalTransparencyModifier=1 end;r.parts[p]={cf=p:GetAttribute("Rest"),group=p:GetAttribute("Group")} end end
55 local function plates(camera)
82  frameCost+=(math.min(dt,.09)-frameCost)*.04
94   if distance>(light and 135 or 245) then
112   if r.full and r.charm~=m:GetAttribute("Charm") then drop(r) end
114    r.charm=m:GetAttribute("Charm")
115    r.detail,r.full=Carving.build(m.Name,r.scale,m:GetAttribute("CoatOverride"),m:GetAttribute("Stage"),m:GetAttribute("Path"),r.charm)
123   if not r.full and distance>(light and 42 or frameCost>.026 and 65 or 96) then
255 local effects=Instance.new("Folder")
256 effects.Name="LocalCombatEffects"
257 effects.Parent=workspace
258 local function piece(size,cf,color,shape)
271  p.Parent=effects
274 local function fade(part,duration,goal,delayTime)
277  Debris:AddItem(part,duration+(delayTime or 0)+.08)
279 local function arc(a,b,color)
292 local function flare(pos,color,radius,element)
293  if light or #effects:GetChildren()>78 then return end
294  local count=element=="Lightning" and 11 or 8
310 local function effect(data)
317  if element=="Lightning" then
350 local function number(data)
375  Debris:AddItem(anchor,.82)
386    Debris:AddItem(shard,.5)
394     if light then return end
413  elseif kind=="Effect" then
415   if camera and (camera.CFrame.Position-data.position).Magnitude<(light and 60 or 150) and #effects:GetChildren()<(light and 38 or 125) then effect(data) end
```

### src/client/Weather.client.luau

```luau
3 local function localPart(name)
11 local drops=Instance.new("ParticleEmitter",cloud)
80   game.Debris:AddItem(meteor,1.2)
```

### src/server/FieldSites.luau

```luau
3 local function build(parent,part)
6  local function make(name,pos,size,color,mat,roll,turn)
12  local function orb(name,pos,size,color,mat)
20   local function at(x,y,z) return origin+V(x,y,z) end
48   local light=Instance.new("PointLight",fire);light.Color=brass;light.Range=18;light.Brightness=2
70     make("Trail marker",V(x,y+1.4,z),V(.45,4,.45),bark,M.Wood)
71     make("Trail ribbon",V(x,y+3,z),V(1.6,.77,.24),tint,M.Fabric,.16)
```
