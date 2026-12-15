(async()=>{const pg=figma.currentPage;pg.name="Field Notes  /  0.412";
const ink="0B1F26",surface="153640",paper="F4F4E8",gold="FFD178",dim="BBD3CD",danger="FF897D";
const paint=h=>[{type:"SOLID",color:figma.util.rgb("#"+h)}];
const face={family:"Montserrat",style:"Bold"};await figma.loadFontAsync(face);
function place(p,a,name,x,y,w,h,c,r=0){p.appendChild(a);a.name=name;a.resize(w,h);a.x=x;a.y=y;a.fills=c?paint(c):[];a.cornerRadius=r;return a}
const box=(p,n,x,y,w,h,c,r)=>place(p,figma.createFrame(),n,x,y,w,h,c,r)
function label(p,s,x,y,size,c=paper){let a=figma.createText();p.appendChild(a);a.fontName=face;a.fontSize=size;a.characters=s;a.fills=paint(c);a.x=x;a.y=y;return a}
const ds=box(pg,"01   /   Field kit",0,0,1536,1720,ink,24)
label(ds,"BEASTBOUND     /     FIELD KIT",48,44,32)
let items={"Journal":[[3,4,11,6,13,6,21,4,21,18,13,20,11,20,3,18,3,4],[12,6,12,20]],"Map":[[2,5,9,3,15,6,22,4,22,19,15,21,9,18,2,20,2,5],[9,3,9,18],[15,6,15,21]],"Pack":[[5,8,8,5,16,5,19,8,20,21,4,21,5,8],[9,5,9,2,15,2,15,5],[8,17,8,13,16,13,16,17]],"Heart":[[12,21,2,11,2,6,6,3,10,4,12,7,14,4,18,3,22,6,22,11,12,21]],"Bolt":[[14,2,4,14,11,14,9,22,20,9,13,9,14,2]],"Leaf":[[4,17,4,11,10,5,21,3,19,14,13,20,7,20,4,17],[2,22,15,9]],"Ice":[[12,2,12,22],[3,7,21,17],[3,17,21,7],[9,4,12,7,15,4],[9,20,12,17,15,20]],"Rush":[[2,7,12,7,8,3,16,3,22,12,16,21,8,21,12,17,2,17],[5,12,16,12]],"Crown":[[2,6,7,11,12,3,17,11,22,6,19,18,5,18,2,6],[6,21,18,21]],"Crest":[[2,2,9,7,12,5,15,7,22,2,20,15,12,22,4,15,2,2],[6,11,10,13],[18,11,14,13],[10,17,14,17,12,19,10,17]]},glyphs={}
for(const [i,[n,ls]] of Object.entries(items).entries()){
 let comp=place(ds,figma.createComponent(),n,56+i*112,136,24,24,null)
 let v=figma.createVector();comp.appendChild(v);v.vectorPaths=ls.map(l=>({windingRule:"NONE",data:l.map((x,i)=>(i%2?" ":i?" L ":"M ")+x).join("")}));v.strokes=paint(gold);v.strokeWeight=2;v.strokeJoin="ROUND";v.strokeCap="ROUND";v.fills=[];glyphs[n]=comp.id;label(ds,n,48+i*112,176,14,dim)
}
const states=["Default","Hover","Pressed","Focused","Disabled","Selected"]
states.forEach((s,i)=>label(ds,s,248+208*i,244,16,dim))
let nine=box(ds,"Nine slice",1230,36,32,32,"FFFFFF",8)
for(const [j,n] of ["Primary","Secondary","Toggle","Slider","Dropdown","Tabs","Card","Tooltip","Progress","Modal","Item slot","Creature card","Toast","Badge","Scrollbar"].entries()){
 label(ds,n,48,308+j*84,18)
 for(const [i,state] of states.entries()){
 let c=place(ds,figma.createComponent(),n+" / "+state,240+208*i,288+j*84,184,64,j===0?[gold,"FFE0A6","E6AF52",gold,"66777C",gold][i]:[surface,"21515B","102B35",surface,"30464C","28636B"][i],12)
 if(i===3){c.strokes=paint(paper);c.strokeWeight=3}
 if(i===4)c.opacity=.64
 if(j===2||j===3||j===8){let bar=box(c,"Track",24,28,136,8,ink,4);box(bar,"Value",0,0,96,8,gold,4);if(j!==8)box(c,"Thumb",110,22,20,20,paper,10)}
 else {c.layoutMode="HORIZONTAL";c.primaryAxisSizingMode="FIXED";c.counterAxisSizingMode="FIXED";c.primaryAxisAlignItems="CENTER";c.counterAxisAlignItems="CENTER";label(c,["Play","Settings","","","Graphics    ▾","Field guide","Timberwood","Pin this camp","","Return to camp?","Trail Bell","Wolf • Lv 8","+10 crowns","Rare","Scroll"][j],0,0,16,j===0?ink:paper)}
 }}
if(ds.findAllWithCriteria({types:["TEXT"]}).some(x=>x.fontName.family!==face.family))throw Error("Font mismatch")

for(const [i,rows] of [["BEASTBOUND","Play","Settings","Credits","FIELD NOTES    /    0.412"],["Gathering companions","Loading your journal","Find a gentle beast near the trail."],["On the trail","Vitality     65 / 90","Energy     45 / 60","Return to Lantern Green","Bolt     Rush     Mend     Burst"],["Trail menu","Continue","Settings","Credits","The world stays live"],["Settings","Music","SFX","UI","Ambience","Voice","Controls & accessibility"],["Controls","Sensitivity","Reduced effects","Subtitles","Reduced motion","Back"],["Companion resting","Summon again","Return"],["Victory","+30 crowns","Continue"],["Ranger","Shall we practice?","Duel","Trade","Leave"],["Market","Supplies","Training","Leave"],["Companions","Wolf     •     Level 8","Fox     •     Level 5","Inspect","Summon"],["Power tree","Bolt","Rush","Mend","Burst","Equip"],["Field guide","Timberwood","Wolf    /    Guarding","Fox    /    Wary","Hare    /    Gentle"],["Companion pack","Trail Bell     •     Starter","Sun Crest     •     3 seals","Star Prism     •     7 seals"],["World map","Oakheart Village","Travel","Pin camp","Gate"],["Bonding","Repeat the calls","Heart       Leaf       Rush","Release"],["Credits","BEASTBOUND","World and interface    /    Nathan","Back"],["Evolution","Dawn    +25 HP","Dusk    +4 attack","Back"],["Practice","Choose a response","Guard","Dodge","Leave"],["Research","Next goal  /  3 species","Reward  /  20 crowns","Auto ration  /  On"],["Commands","Follow","Guard","Retreat","Summon"],["Crafting","Rations","Materials","Back"],["Expedition log","Visit a camp","Complete a contract","Track"],["Milestones","First bond","Six habitats","Full catalog"],["Ranger standings","Region","Bonds","Crests"],["Today","Study a new species","Meet a ranger","Return to camp"],["First steps","Find a gentle beast","Approach within 12 studs","Repeat the calls"]].entries()){
 let a=box(pg,rows[0],1648+i%4*1040,Math.floor(i/4)*640,960,560,ink,16)
 label(a,"FIELD NOTES     /     "+String(i+1).padStart(2,"0"),48,48,14,gold)
 label(a,rows[0],48,90,i===0?56:36)
 let mark=(await figma.getNodeByIdAsync(glyphs.Crest)).createInstance();a.appendChild(mark);mark.rescale(9);mark.x=648;mark.y=164
 rows.slice(1).forEach((s,k)=>{
 let primary=k===0&&[0,3,6,7].includes(i)
 let row=box(a,s,48,192+k*56,456,48,primary?gold:surface,12);label(row,s,16,13,16,primary?ink:paper)
 if(i===4&&k<5){let bar=box(row,"Track",160,21,264,6,ink,3);box(bar,"Gain",0,0,204,6,gold,3)}
 })
}
const guide=box(pg,"The Expanse   /   Lake guide",1648,2600,1080,720,ink,24)
label(guide,"FIELD GUIDE    /    07 OF 18",48,40,14,gold)
label(guide,"Rimeglass Lake",48,78,36)
label(guide,"61 – 70    /    180 SPECIES",754,90,18,dim)
const column=box(guide,"Habitat",612,164,420,500,surface,18)
label(column,"BOREALISK",24,40,32)
label(column,"WATER    /    HUNTER",24,94,16,gold)
for(let i=0;i<12;i++){const scale=box(column,"Scute",58+i*23,206+36*Math.sin(i*.54),38-i*1.55,38-i*1.55,i%3===0?gold:"79DAE4",8);scale.rotation=Math.cos(i*.54)*20}
label(column,"Defends its stretch of water.",24,342,18,dim)
const go=box(column,"Find lake",24,405,372,63,gold,12);label(go,"Open atlas",124,18,20,ink)
;["Snowbell","Iceveil","Brinetooth","Borealisk","Frostgull","Rimefly","Northwind","Tuftbuck","Paleclaw","Snowram"].forEach((n,i)=>{
 const card=box(guide,n,48+i%2*274,164+Math.floor(i/2)*104,258,84,i===3?"167C77":surface,12)
 label(card,(i+61)+"   "+n,16,14,19);label(card,i<4?"WATER":i<7?"SKY":"SHORE",16,49,13,i===3?gold:dim)
})
figma.viewport.scrollAndZoomIntoView([guide])
return [pg.id,...pg.findAll().map(x=>x.id)]
})().then(()=>figma.closePlugin()).catch(e=>figma.closePlugin(String(e)))
