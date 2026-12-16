-- Learned IDs are stable across evolution, rarity changes and rejoining.
local C=require(script.Parent.Config)
local Moves=require(script.Parent.Signatures)
local Paths={}
local schools={
 Offense={"double","execute","drain","strike"},
 Defense={"heal","reflect","shield","weaken"},
 Mobility={"dash","slow","haste","retreat"},
 Elemental={"hybrid","burn","area","slow"},
 Utility={"energy","cleanse","heal","expose"},
 Evolution={"drain","hybrid","execute","area"}
}
local words={double="Echo",execute="Finale",drain="Siphon",strike="Fang",heal="Bloom",reflect="Mirror",
 shield="Shell",weaken="Dusk",dash="Dive",slow="Snare",haste="Stride",retreat="Escape",hybrid="Fusion",
 burn="Flare",area="Nova",energy="Spring",cleanse="Purity",expose="Mark"}
local affinities={Fire="Ember",Ice="Frost",Lightning="Volt",Nature="Grove"}
local traits={Guardian="Oath",Swiftborn="Gale",Precision="Focus",Regenerator="Life"}
local extras={}
for branch,kinds in schools do
 for i=1,4 do
  extras[branch..(10+i)]={branch=branch,kinds=kinds,index=i,parent=branch..({7,8,9,10})[i]}
 end
end
function Paths.node(g,id)
 if C.Nodes[id] then return C.Nodes[id] end
 local ext=extras[id]
 if not ext or not g or not Moves[g.species] then return end
 local move=Moves[g.species]
 local i=ext.index
 local trait=table.find(C.Traits,g.trait) or 1
 local offset=(move.id+trait+math.floor((g.seed or 0)/13))%4
 local kind=ext.kinds[1+(i-1+offset)%4]
 local prefix=({affinities[g.element] or "Star",traits[g.trait] or "Wild",move.name:match("• (.+)") or move.kind,affinities[g.secondary] or "Moon"})[i]
 local strength=({34,39,42,46})[i]
 local favored=({Ward="Defense",Expose="Elemental",Mend="Utility",Strike="Offense"})[move.role]==ext.branch
 return {branch=ext.branch,tier=i+10,requires=ext.parent,name=prefix.." "..words[kind],kind=kind,
  cost=20+2*i-(favored and 4 or 0),cd=8+i,range=kind=="area" and 14 or 30,damage=strength,
  bonus=({ "Restore 6 energy","Heal 8 HP","Gain 4 resonance","Gain 2s haste" })[i]}
end
function Paths.edit(data,action,arg)
 if type(arg)~="table" or type(arg.index)~="number" or arg.index%1~=0 or type(arg.id)~="string" then return false end
 local g=data.creatures[arg.index]
 if not g or g.seed~=arg.seed then return false end
 local n=Paths.node(g,arg.id)
 if action=="Skill" then
  if not n or g.points<1 or g.nodes[arg.id] or (n.requires and not g.nodes[n.requires]) then return false end
  g.nodes[arg.id]=true
  g.points-=1
 elseif action=="Equip" then
  local slot=arg.slot
  if type(slot)~="number" or slot%1~=0 or slot<1 or slot>4 or not (C.Powers[arg.id] or (n and g.nodes[arg.id])) then return false end
  local slots=g.slots or {"Bolt","Burst","Mend","Rush"}
  local old=table.find(slots,arg.id)
  if old then slots[old]=slots[slot] end
  slots[slot]=arg.id
  g.slots=slots
 else return false end
 return true
end
return Paths
