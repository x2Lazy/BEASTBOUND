// Run in the Figma Plugin API context to create a new layout page. Roblox supplies live viewport artwork.
const page=figma.createPage();page.name='410 • Skytrail';await figma.setCurrentPageAsync(page)
const paint=h=>[{type:"SOLID",color:figma.util.rgb(h)}]
const box=(p,name,x,y,w,h,c,r=20)=>{const a=figma.createFrame();p.appendChild(a);a.name=name;a.resize(w,h);a.x=x;a.y=y;a.fills=paint(c);a.cornerRadius=r;return a}
const font={family:'Inter',style:'Black'};await figma.loadFontAsync(font)
function label(p,s,x,y,n,c='#FFFFFF'){const t=figma.createText();p.appendChild(t);t.fontName=font;t.fontSize=n;t.characters=s;t.x=x;t.y=y;t.fills=paint(c)}
const btn=figma.createComponent();page.appendChild(btn);btn.name='Skytrail / Action';btn.resize(312,78);btn.y=-140;btn.cornerRadius=20;btn.fills=paint('#1275DE');btn.strokes=paint('#132448');btn.strokeWeight=4;label(btn,'PLAY',24,17,34)
function action(p,t,x,y,c){let b=btn.createInstance();p.appendChild(b);b.x=x;b.y=y;b.fills=paint(c);let l=b.findOne(v=>v.type==='TEXT');if(l?.type==='TEXT')l.characters=t}
const a=box(page,'Welcome',0,0,1024,620,'#10254C');box(a,'Sky',12,12,1000,596,'#1869BC')
label(a,'THE LIVING KINGDOM',58,84,20,'#B1FFFF');label(a,'BEASTBOUND',52,116,99,'#FFDC53')
label(a,'Your adventure starts in Oakheart.',58,256,30)
action(a,'PLAY',58,407,'#10865C');action(a,'HOW TO PLAY',390,407,'#8849CF')
const b=box(page,'Companion pack',1090,0,1024,620,'#10254C');label(b,'COMPANION PACK',42,36,48,'#FFDC53')
label(b,'Pick a charm for your active companion',44,106,22)
for(const [i,t] of ['Trail Bell','Sun Crest','Star Prism'].entries()){const x=36+i*324;let panel=box(b,t,x,176,302,380,['#086CCD','#CD5230','#7037C0'][i]);label(panel,t,24,26,34);label(panel,['Starter','3 seals','7 seals'][i],24,84,24);action(panel,'EQUIP',20,288,'#087950');let act=panel.findOne(v=>v.type==='INSTANCE');if(act?.type==='INSTANCE')act.resize(262,72)}
return [a.id,b.id]
