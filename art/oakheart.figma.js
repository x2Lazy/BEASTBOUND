const page=figma.createPage();page.name="411 • Oakheart";await figma.setCurrentPageAsync(page)
const H=h=>[{type:'SOLID',color:figma.util.rgb('#'+h)}]
const font={family:'Inter',style:'Bold'},black={family:'Inter',style:'Black'};await figma.loadFontAsync(font);await figma.loadFontAsync(black)
function box(p,name,x,y,w,h,c,r=0,obj=figma.createFrame()){p.appendChild(obj);obj.name=name;obj.resize(w,h);obj.x=x;obj.y=y;obj.fills=H(c);obj.cornerRadius=r;return obj}
function label(p,t,x,y,n,c='FFF7DE'){const l=figma.createText();p.appendChild(l);l.fontName=n>=25?black:font;l.fontSize=n;l.characters=t;l.fills=H(c);l.x=x;l.y=y;return l}
const button=box(page,'Oakheart / Primary',0,-112,240,68,'FFCB60',17,figma.createComponent())
const baseLabel=label(button,'Play',0,15,30,'142E34');baseLabel.textAutoResize='NONE';baseLabel.resize(240,42);baseLabel.textAlignHorizontal='CENTER'
function action(p,name,x,y,c='FFCB60'){const a=button.createInstance();p.appendChild(a);a.x=x;a.y=y;a.fills=H(c);const l=a.findOne(n=>n.type==='TEXT');if(l?.type==='TEXT'){l.characters=name;}return a}
const title=box(page,'01 • Landing',0,0,1440,810,'102C35')
const art=box(title,'Valley • ForgeGUI',0,0,1440,810,'12404A')
const fade=box(title,'Contrast',0,0,950,810,'081E25');fade.fills=[{type:'GRADIENT_LINEAR',gradientTransform:[[1,0,0],[0,1,0]],gradientStops:[{position:0,color:{r:.01,g:.07,b:.11,a:.86}},{position:1,color:{r:.01,g:.1,b:.15,a:0}}]}]
label(title,'O A K H E A R T    /    0 . 4 1 1',89,199,16,'FFCB60')
label(title,'BEASTBOUND',82,240,78)
label(title,'Find your first companion.',90,352,27,'C5EEE1')
action(title,'Play',89,451);action(title,'How to play',345,451,'AAF0D4')
const hud=box(page,'02 • Trail HUD',0,900,1440,810,'81AA92')
const pane=box(hud,'Companion',24,24,322,174,'103440',22)
label(pane,'COMPANION      /      01',18,14,12,'86DEC4');label(pane,'Sabertooth',18,33,26)
for(let i=0;i<3;i++){const c=['FF827A','69D8FB','FFD372'][i];label(pane,['Health','Energy','Resonance'][i],18,72+31*i,12);box(pane,'Rail',18,90+i*31,280,7,'325365',4);box(pane,'Value',18,90+i*31,[240,198,121][i],7,c,4)}
for(let i=0;i<3;i++){const a=box(hud,'Navigation',1010+i*139,24,130,52,'103440',16);label(a,['Journal','Powers','Pack'][i],25,16,16)}
const bar=box(hud,'Move palette',294,667,852,119,'102E37',18)
for(let i=0;i<4;i++){const b=box(bar,'Skill',10+i*210,9,201,56,['225F80','903D44','16715E','634A89'][i],12);label(b,['Bolt','Burst','Mend','Rush'][i],22,9,19);label(b,'Ready',22,33,12,'FFF2AC')}
for(let i=0;i<6;i++)label(bar,['Summon','Attack','Follow','Defend','Retreat','Tame'][i],36+i*140,84,16)
const sprites=box(page,'03 • ForgeGUI source tiles',1510,0,768,768,'224A52')
return {page:page.id,title:title.id,hud:hud.id,art:art.id,sprites:sprites.id}
