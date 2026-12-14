local C={}
C.Reactions={
 Dodge={key="Z",cost=12,cd=3.2,window=.52},
 Guard={key="C",cost=15,cd=5,window=1.85},
 Counter={key="V",cost=10,cd=4,window=.59},
 Ultimate={key="U",cost=0,cd=14,window=.95},
}
C.Advantage={Fire="Nature",Nature="Lightning",Lightning="Ice",Ice="Fire"}
function C.matchup(a,b)
 return C.Advantage[a]==b and 1.25 or C.Advantage[b]==a and .8 or 1
end
C.Elements={"Fire","Ice","Lightning","Nature"}
C.Colors={Fire=Color3.fromRGB(255,110,45),Ice=Color3.fromRGB(100,210,255),Lightning=Color3.fromRGB(255,220,70),Nature=Color3.fromRGB(100,235,130)}
C.Bestiary=require(script.Parent:WaitForChild("Bestiary"))
C.Species=C.Bestiary.byName
C.Traits={"Guardian","Swiftborn","Precision","Regenerator"}
C.Powers={Bolt={cost=15,cd=4,range=35,damage=24},Burst={cost=25,cd=8,range=12,damage=34},Mend={cost=30,cd=12,range=0,damage=0},Rush={cost=20,cd=6,range=24,damage=20}}
C.Nodes={}
C.Nodes.Offense1={branch="Offense",tier=1,requires=nil,name="Rending Bite",kind="bleed",cost=14,cd=5,range=28,damage=15}
C.Nodes.Offense2={branch="Offense",tier=2,requires="Offense1",name="Crushing Fang",kind="strike",cost=16,cd=6,range=28,damage=18}
C.Nodes.Offense3={branch="Offense",tier=3,requires="Offense2",name="Twin Fang",kind="double",cost=18,cd=7,range=28,damage=21}
C.Nodes.Offense4={branch="Offense",tier=4,requires="Offense3",name="Execution",kind="execute",cost=20,cd=8,range=28,damage=24}
C.Nodes.Offense5={branch="Offense",tier=5,requires="Offense4",name="Sundering Claw",kind="expose",cost=22,cd=9,range=28,damage=27}
C.Nodes.Offense6={branch="Offense",tier=6,requires="Offense5",name="Blood Hunt",kind="drain",cost=24,cd=10,range=28,damage=30}
C.Nodes.Offense7={branch="Offense",tier=7,requires="Offense6",name="Predator Roar",kind="weaken",cost=26,cd=11,range=28,damage=33}
C.Nodes.Offense8={branch="Offense",tier=8,requires="Offense7",name="Savage Circle",kind="area",cost=28,cd=12,range=12,damage=36}
C.Nodes.Offense9={branch="Offense",tier=9,requires="Offense8",name="Ambush",kind="dash",cost=30,cd=13,range=28,damage=39}
C.Nodes.Offense10={branch="Offense",tier=10,requires="Offense9",name="Apex Strike",kind="execute",cost=32,cd=14,range=28,damage=42}
C.Nodes.Defense1={branch="Defense",tier=1,requires=nil,name="Stone Guard",kind="shield",cost=14,cd=5,range=28,damage=15}
C.Nodes.Defense2={branch="Defense",tier=2,requires="Defense1",name="Renewal",kind="heal",cost=16,cd=6,range=28,damage=18}
C.Nodes.Defense3={branch="Defense",tier=3,requires="Defense2",name="Iron Pulse",kind="area",cost=18,cd=7,range=12,damage=21}
C.Nodes.Defense4={branch="Defense",tier=4,requires="Defense3",name="Thorn Guard",kind="reflect",cost=20,cd=8,range=28,damage=24}
C.Nodes.Defense5={branch="Defense",tier=5,requires="Defense4",name="Fortify",kind="shield",cost=22,cd=9,range=28,damage=27}
C.Nodes.Defense6={branch="Defense",tier=6,requires="Defense5",name="Purify",kind="cleanse",cost=24,cd=10,range=28,damage=30}
C.Nodes.Defense7={branch="Defense",tier=7,requires="Defense6",name="Last Stand",kind="heal",cost=26,cd=11,range=28,damage=33}
C.Nodes.Defense8={branch="Defense",tier=8,requires="Defense7",name="Guardian Roar",kind="weaken",cost=28,cd=12,range=28,damage=36}
C.Nodes.Defense9={branch="Defense",tier=9,requires="Defense8",name="Counter Fang",kind="reflect",cost=30,cd=13,range=28,damage=39}
C.Nodes.Defense10={branch="Defense",tier=10,requires="Defense9",name="Citadel",kind="shield",cost=32,cd=14,range=28,damage=42}
C.Nodes.Mobility1={branch="Mobility",tier=1,requires=nil,name="Quickstep",kind="dash",cost=14,cd=5,range=28,damage=15}
C.Nodes.Mobility2={branch="Mobility",tier=2,requires="Mobility1",name="Frost Snare",kind="slow",cost=16,cd=6,range=28,damage=18}
C.Nodes.Mobility3={branch="Mobility",tier=3,requires="Mobility2",name="Pounce",kind="dash",cost=18,cd=7,range=28,damage=21}
C.Nodes.Mobility4={branch="Mobility",tier=4,requires="Mobility3",name="Wind Retreat",kind="retreat",cost=20,cd=8,range=28,damage=24}
C.Nodes.Mobility5={branch="Mobility",tier=5,requires="Mobility4",name="Flash Fang",kind="double",cost=22,cd=9,range=28,damage=27}
C.Nodes.Mobility6={branch="Mobility",tier=6,requires="Mobility5",name="Tripwire",kind="slow",cost=24,cd=10,range=28,damage=30}
C.Nodes.Mobility7={branch="Mobility",tier=7,requires="Mobility6",name="Slipstream",kind="haste",cost=26,cd=11,range=28,damage=33}
C.Nodes.Mobility8={branch="Mobility",tier=8,requires="Mobility7",name="Blink Strike",kind="dash",cost=28,cd=12,range=28,damage=36}
C.Nodes.Mobility9={branch="Mobility",tier=9,requires="Mobility8",name="Gale Circle",kind="area",cost=30,cd=13,range=12,damage=39}
C.Nodes.Mobility10={branch="Mobility",tier=10,requires="Mobility9",name="Phantom Rush",kind="dash",cost=32,cd=14,range=28,damage=42}
C.Nodes.Elemental1={branch="Elemental",tier=1,requires=nil,name="Ember Lance",kind="burn",cost=14,cd=5,range=28,damage=15}
C.Nodes.Elemental2={branch="Elemental",tier=2,requires="Elemental1",name="Glacial Lock",kind="slow",cost=16,cd=6,range=28,damage=18}
C.Nodes.Elemental3={branch="Elemental",tier=3,requires="Elemental2",name="Arc Chain",kind="area",cost=18,cd=7,range=12,damage=21}
C.Nodes.Elemental4={branch="Elemental",tier=4,requires="Elemental3",name="Briar Fang",kind="bleed",cost=20,cd=8,range=28,damage=24}
C.Nodes.Elemental5={branch="Elemental",tier=5,requires="Elemental4",name="Steam Veil",kind="weaken",cost=22,cd=9,range=28,damage=27}
C.Nodes.Elemental6={branch="Elemental",tier=6,requires="Elemental5",name="Wildfire",kind="burn",cost=24,cd=10,range=28,damage=30}
C.Nodes.Elemental7={branch="Elemental",tier=7,requires="Elemental6",name="Thunder Frost",kind="slow",cost=26,cd=11,range=28,damage=33}
C.Nodes.Elemental8={branch="Elemental",tier=8,requires="Elemental7",name="Storm Bloom",kind="drain",cost=28,cd=12,range=28,damage=36}
C.Nodes.Elemental9={branch="Elemental",tier=9,requires="Elemental8",name="Crystal Storm",kind="area",cost=30,cd=13,range=12,damage=39}
C.Nodes.Elemental10={branch="Elemental",tier=10,requires="Elemental9",name="Elemental Convergence",kind="hybrid",cost=32,cd=14,range=28,damage=42}
C.Nodes.Utility1={branch="Utility",tier=1,requires=nil,name="Spirit Mend",kind="heal",cost=14,cd=5,range=28,damage=15}
C.Nodes.Utility2={branch="Utility",tier=2,requires="Utility1",name="Energy Well",kind="energy",cost=16,cd=6,range=28,damage=18}
C.Nodes.Utility3={branch="Utility",tier=3,requires="Utility2",name="Dispel",kind="cleanse",cost=18,cd=7,range=28,damage=21}
C.Nodes.Utility4={branch="Utility",tier=4,requires="Utility3",name="Siphon",kind="drain",cost=20,cd=8,range=28,damage=24}
C.Nodes.Utility5={branch="Utility",tier=5,requires="Utility4",name="Binding Roots",kind="slow",cost=22,cd=9,range=28,damage=27}
C.Nodes.Utility6={branch="Utility",tier=6,requires="Utility5",name="War Cry",kind="haste",cost=24,cd=10,range=28,damage=30}
C.Nodes.Utility7={branch="Utility",tier=7,requires="Utility6",name="Fracture",kind="expose",cost=26,cd=11,range=28,damage=33}
C.Nodes.Utility8={branch="Utility",tier=8,requires="Utility7",name="Second Wind",kind="energy",cost=28,cd=12,range=28,damage=36}
C.Nodes.Utility9={branch="Utility",tier=9,requires="Utility8",name="Life Exchange",kind="drain",cost=30,cd=13,range=28,damage=39}
C.Nodes.Utility10={branch="Utility",tier=10,requires="Utility9",name="Sanctuary",kind="heal",cost=32,cd=14,range=28,damage=42}
C.Nodes.Evolution1={branch="Evolution",tier=1,requires=nil,name="Awakened Fang",kind="strike",cost=14,cd=5,range=28,damage=15}
C.Nodes.Evolution2={branch="Evolution",tier=2,requires="Evolution1",name="Primal Hide",kind="shield",cost=16,cd=6,range=28,damage=18}
C.Nodes.Evolution3={branch="Evolution",tier=3,requires="Evolution2",name="Ancient Roar",kind="weaken",cost=18,cd=7,range=28,damage=21}
C.Nodes.Evolution4={branch="Evolution",tier=4,requires="Evolution3",name="Spectral Hunt",kind="dash",cost=20,cd=8,range=28,damage=24}
C.Nodes.Evolution5={branch="Evolution",tier=5,requires="Evolution4",name="Titan Pulse",kind="area",cost=22,cd=9,range=12,damage=27}
C.Nodes.Evolution6={branch="Evolution",tier=6,requires="Evolution5",name="Phoenix Heart",kind="heal",cost=24,cd=10,range=28,damage=30}
C.Nodes.Evolution7={branch="Evolution",tier=7,requires="Evolution6",name="Primal Surge",kind="haste",cost=26,cd=11,range=28,damage=33}
C.Nodes.Evolution8={branch="Evolution",tier=8,requires="Evolution7",name="Eclipse Bite",kind="drain",cost=28,cd=12,range=28,damage=36}
C.Nodes.Evolution9={branch="Evolution",tier=9,requires="Evolution8",name="Cataclysm",kind="area",cost=30,cd=13,range=12,damage=39}
C.Nodes.Evolution10={branch="Evolution",tier=10,requires="Evolution9",name="Ascendant Wrath",kind="hybrid",cost=32,cd=14,range=28,damage=42}
for _,branch in ipairs({"Offense","Defense","Mobility","Elemental","Utility","Evolution"}) do
 for i=2,10 do C.Nodes[branch..i].requires=branch..math.floor(i/2) end
end
return C
