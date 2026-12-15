"""Build editable voxel assemblies and native Roblox part records. Run with Blender in background mode."""
from pathlib import Path
import bpy, math, mathutils, random, json, re, sys
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from collections import defaultdict
here=Path(__file__).resolve().parent
shared=here.parent/'src/shared'
catalog=[line.split() for line in (shared/'Bestiary.luau').read_text().split('local catalog=[[')[1].split(']]')[0].strip().splitlines()]
outer='frontier' in sys.argv
catalog=catalog[60:] if outer else catalog[:60]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='Expanse | 120' if outer else 'Creatures | 60'
materials={}
def material(h):
 if h not in materials:
  m=bpy.data.materials.new('Pigment '+h)
  m.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(h))+(1,)
  m.use_nodes=True
  m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=m.diffuse_color
  materials[h]=m
 return materials[h]
def mix(a,b,k):
 return ''.join('%02X'%round(i*(1-k)+j*k) for i,j in zip(bytes.fromhex(a),bytes.fromhex(b)))
def box(x,y,z,w,h,d,c,g='body',rx=0,ry=0,rz=0):
 parts.append((g,c,*[round(q,3) for q in (x,y,z,w,h,d,rx,ry,rz)]))
# Each motion group is one Blender mesh with independently editable cuboids.
def assembly(name,palette,origin,scale,collection):
 groups=defaultdict(list)
 for p in parts:groups[p[0]].append(p)
 root=bpy.data.objects.new(name,None);collection.objects.link(root)
 root.location=origin;root.scale=(scale,)*3;root.empty_display_size=.1
 for g,items in groups.items():
  verts=[];faces=[];cols=[]
  for _,c,x,y,z,w,h,d,u,v,r in items:
   mat=Matrix.Rotation(radians(u),3,'X')@Matrix.Rotation(radians(v),3,'Y')@Matrix.Rotation(radians(r),3,'Z')
   i=len(verts)
   for a,b,k in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]:
    px,py,pz=mat@Vector((a*w/2,b*h/2,k*d/2))+Vector((x,y,z))
    verts.append((px,-pz,py))
   for f in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
    faces.append(tuple(i+j for j in f));cols.append(c)
  mesh=bpy.data.meshes.new(name+' · '+g);mesh.from_pydata(verts,[],faces)
  for h in palette:mesh.materials.append(material(h))
  mesh.polygons.foreach_set('material_index',cols);mesh.update()
  o=bpy.data.objects.new(mesh.name,mesh);collection.objects.link(o);o.parent=root
  mod=o.modifiers.new('Edge lights','BEVEL');mod.width=.009;mod.segments=1;mod.limit_method='ANGLE'
 return root
def collection(name):
 col=bpy.data.collections.new(name);scene.collection.children.link(col);return col
groups=[collection(s) for s in ['01 Timberwood','02 Whispering','03 Stonepeak','04 Ruins','05 Wildlands','06 Arena']]
if outer:
 groups=[collection('Lake %02d'%(i+1)) for i in range(12)]
models={};records={};roots={}
def rounded(x,y,z,w,h,d,c,g='body',cut=.16):
 # Three overlapping rectangular sections create stepped edges on every axis.
 box(x,y,z,w,h-cut*2,d-cut*2,c,g)
 box(x,y,z,w-cut*2,h,d-cut*2,c,g)
 box(x,y,z,w-cut*2,h-cut*2,d,c,g)
def chain(points,width,c,g,taper=.8):
 for a,b in zip(points,points[1:]):
  x,y,z=a;dx,dy,dz=(b[i]-a[i] for i in range(3))
  length=math.sqrt(dx*dx+dy*dy+dz*dz)
  box(x+dx*.5,y+dy*.5,z+dz*.5,width,length+width*.38,width,c,g,
      math.degrees(math.atan2(dz,dy)),0,-math.degrees(math.asin(dx/max(length,.001))))
  width*=taper
# Individual shoulder span, height, length, ear and crest signature in catalog order.
traits=[
(100,108,108,4),(85,95,111,5),(90,95,83,2),(113,84,105,3),(95,90,100,1),(92,117,113,6),(122,87,106,3),(101,103,95,4),(128,113,110,5),(112,84,76,2),
(84,104,83,5),(89,106,92,3),(90,100,89,6),(123,80,110,4),(82,104,94,2),(78,90,88,1),(96,106,98,5),(95,119,111,4),(105,83,79,3),(94,109,107,6),
(101,87,82,2),(89,123,100,3),(105,94,95,4),(109,90,89,1),(135,115,118,6),(93,107,112,4),(91,109,119,2),(119,89,113,5),(112,101,94,4),(97,116,123,6),
(117,91,88,3),(76,78,112,1),(77,126,96,2),(81,102,101,5),(118,74,132,3),(85,117,116,4),(124,117,112,6),(121,103,98,5),(130,97,107,6),(79,92,137,4),
(78,128,99,2),(84,143,95,4),(115,89,107,5),(109,111,113,3),(139,110,122,2),(79,115,117,1),(140,119,116,6),(106,99,102,3),(70,135,109,5),(110,118,93,6),
(96,79,114,4),(98,85,91,2),(126,107,109,5),(115,105,115,3),(82,110,94,4),(139,75,122,6),(87,127,115,3),(117,116,124,5),(88,108,145,4),(122,122,132,6)]
# Curves are baked from Blender at two-frame intervals. Z lift, pitch, roll, gape, stride.
clips={
'Walk':[(0,0,0,0,0),(.09,3,3,0,27),(0,0,0,0,0),(.09,3,-3,0,-27),(0,0,0,0,0)],
'Run':[(0,-8,0,6,-35),(.27,3,2,12,10),(.12,7,0,4,43),(-.1,-3,-2,10,8),(0,-8,0,6,-35)],
'Leap':[(0,0,0,0,0),(-.24,8,0,0,-22),(.85,-16,0,17,23),(1.12,0,0,12,32),(.48,14,0,7,5),(-.18,9,0,2,-20),(0,0,0,0,0)],
'Sleeping':[(-.49,16,8,0,0),(-.41,13,7,1,0),(-.49,16,8,0,0)],
'Feeding':[(0,21,0,2,0),(-.09,30,0,16,0),(0,21,0,2,0)],
'Drinking':[(-.1,32,0,1,0),(-.16,36,0,9,0),(-.1,32,0,1,0)],
'Grooming':[(0,4,0,0,0),(-.07,17,23,12,0),(0,11,17,2,0),(-.04,18,24,8,0),(0,4,0,0,0)],
'Limp':[(0,4,0,4,-13),(.04,9,9,7,14),(-.16,11,-5,8,5),(0,4,0,4,-13)],
'Pant':[(0,7,0,6,0),(.07,3,0,18,0),(0,7,0,6,0)],
}
for name,lift,tilt,roll,jaw in [('Bite',.1,18,0,32),('Wolf',.46,12,7,30),('Bear',.61,21,-7,23),('Fox',.31,-6,26,13),('Cast',.39,-17,0,20),('Ultimate',.8,-15,15,32)]:
 clips[name]=[(0,0,0,0,0),(-.15,-13,-roll*.5,jaw*.3,-7),(lift,-19,-roll,jaw,16),(lift*.5,tilt,roll,4,23),(-.11,8,roll*.3,1,-8),(0,0,0,0,0)]

if outer:traits=[(87+i*13%27,90+i*17%24,92+i*7%29,2+i%5) for i in range(120)]
def aquatic(i,f):
 ray=f=='ray'
 snake=f=='serpent'
 h=.62 if ray else 1.21
 rounded(0,1.8,-.9,1.52,h,2.2,0,'head')
 box(0,1.8-h*.47,-1.44,1.12,.22,1.33,3,'jaw',rx=-5)
 for side in (-1,1):
  box(.74*side,1.9,-1.39,.12,.29,.32,4,'eyes')
  box(.81*side,1.93,-1.45,.06,.16,.13,6,'eyes')
  for k in range(3):box(.74*side,1.76,-.92+k*.22,.1,h*.52,.09,2,'head',rx=16)
  for k in range(5 if ray else 2):
   box(side*(1.05+k*.5),1.79+k*.11,k*.23,.73,.18, (2.55 if ray else 1.35)-k*.38,6 if k==1 else 0,'wing'+str(side),rz=side*12)
  if snake:
   box(.48*side,2.62,-.66,.24,1.38,.28,7,'head',rx=31,rz=-side*18)
  if f=='shark':
   for k in range(4):box(side*.56,1.37,-1.83+k*.25,.09,.26,.11,5,'head',rx=-16)
 count=16+i//20 if snake else 5
 for k in range(count):
  z=.13+k*(.78 if snake else .51)
  r=1-k*.79/count
  g='coil'+str(k+1)
  box(0,1.8,z,1.39*r,h*r,1.15 if snake else .83,1 if k%4==2 else 0,g)
  box(0,1.8-h*r*.47,z,r,.13,.88 if snake else .62,3,g)
  if snake or k==1:box(0,1.8+h*r*.6,z,.16,r*(1.46 if f=='shark' else .64),.38,6,g,rx=27)
 for side in (-1,1):box(0,1.8+side*.39,z+.47,.19,1.25,.55,6,g,rx=side*38)
def creature(i,n,f,color,k):
 rng=random.Random(i+409)
 color={'Sabertooth':'ED9635','Lynx':'E4E4F0','Emberdrake':'803631','Snowshoe':'FFF4F5','Jadehorn':'D8FFF2','Wyvern':'3259B5','Thunderbird':'286FC1','Rhino':'86798F','Moonhare':'E7C9FF','Orchidcat':'D16691'}.get(n,color)
 gem=['64E6FA','F86B95','FFD14F','85FBC8','FF6D39','A4C0FF'][i%6]
 gem={'Sabertooth':'FFBB34','Lynx':'41DDF8','Snowshoe':'EF4383','Jadehorn':'F7B43E','Thunderbird':'CC45FC','Emberdrake':'FF6325'}.get(n,gem)
 palette=[color,mix(color,'1F132C',.34),mix(color,'FFF4DA',.27),mix(color,'FFF6E6',.87),'221C2C','FFFAE6',gem,'F2AA37','AF4256',mix(color,'17122A',.65),'77C456','37BDE3']
 if f in ('serpent','koi','shark','ray'):
  aquatic(i,f)
  return palette
 if n=='Lynx':palette[1]='656780'
 bird=f=='bird';bug=f=='insect';drake=f=='dragon';shell=f=='turtle';lizard=f=='lizard'
 hoof=f in ('bison','deer','goat','pig');tiny=f=='rabbit'
 bulk=f in ('bison','stout','pig') or n in ('SunLion','Sabertooth')
 head='head'
 h=1.27 if shell or lizard else 2.18 if hoof and f!='pig' else 2.45 if bug else 1.72 if tiny else 1.92
 w=2.43 if bulk or shell else 1.67 if f=='deer' else 1.94
 length=4.12 if f=='cat' else 2.52 if tiny or bird else 3.95 if lizard or drake else 3.38
 depth=1.23 if shell or lizard else 2.05 if bulk else 1.74
 y=h+(.31 if shell or lizard else 1.54 if bird or f in ('deer','goat') else .73 if bulk else .97)
 z=-length*.48-(.54 if lizard else .08)
 face=1.55 if f in ('deer','goat') else 2.14 if bulk or tiny else 1.91
 rounded(0,h,0,w,depth,length,0,cut=.24)
 box(0,h+depth*.49,.04,w*.65,.17,length-.86,1)
 box(0,h-depth*.4,-.12,w*.75,.45,length-.36,3)
 rounded(0,h+.43,z+.6,w*.84,y-h+1.03,1.34,0)
 for j in range(3):
  box(0,h-.26+j*.34,z+.04,w*(.47+j*.09),.46,.69,3,'body',-14)
 rounded(0,y,z,face,1.58,1.69,0,head,.23)
 box(0,y+.76,z-.03,face*.52,.19,.87,2,head)
 muzzle=1.47 if lizard or drake else .54 if tiny or f=='cat' else .93
 if tiny:
  for j in range(2):
   box(0,y-.24,z-1.11-j*.12,1.45-j*.41,.54-j*.26,.39,3,head)
  box(0,y-.19,z-1.41,.33,.22,.15,8,head)
  for s in (-1,1):box(.12*s,y-.58,z-1.26,.19,.28,.14,5,head)
 elif bird:
  for j in range(3):box(0,y-.11-j*.095,z-.89-j*.32,.77-j*.2,.43-j*.065,.57 if k!='bill' else 1.05,7,head,9)
 elif not bug:
  box(0,y-.46,z-.92-muzzle*.36,face*.59,.36,muzzle+.14,3,'jaw')
  box(0,y-.34,z-.97-muzzle*.36,face*.58,.17,muzzle+.12,4,'jaw')
  if drake or f=='cat':box(0,y-.39,z-1.05-muzzle*.36,.54,.18,muzzle+.1,8,'jaw')
  rounded(0,y-.09,z-.75-muzzle*.42,face*.65,.56,muzzle+.24,3,head,.1)
  box(0,y+.02,z-.87-muzzle*.95,.58,.28,.22,8 if f=='pig' or tiny else 4,head)
  box(0,y+.18,z-.79-muzzle*.92,.35,.06,.13,2,head)
 for s in (-1,1):
  def side(x,Y,Z,W,H,D,c,G=head,rx=0,ry=0,rz=0):box(s*x,Y,Z,W,H,D,c,G,rx,s*ry,s*rz)
  # Eye rims, iris, pupil, catchlight and expressive brow.
  ex=face*.322;ey=y+(.14 if tiny else .22);ez=z-.8
  side(ex,ey,ez,.49,.49,.19,4,'eyes')
  side(ex,ey-.02,ez-.1,.34,.34,.08,6,'eyes')
  side(ex-.04,ey+.01,ez-.15,.15,.29,.055,4,'eyes')
  side(ex+.084,ey+.09,ez-.19,.104,.11,.045,5,'eyes')
  side(ex,ey+.25,ez-.09,.59,.14,.21,9,rz=16 if not tiny else -7)
  side(face*.475,y+.08,z-.28,.14,.32,.55,1)
  for j in range(3):
   side(face*.435+j*.055,y-.13-j*.19,z-.47+j*.32,.35,.55-j*.065,.51,3 if j<2 else 2,rx=14,rz=-19)
  if not (bug or bird or shell or lizard):
   height=1.67 if tiny else 1.05 if f=='vulpine' else .55 if bulk else .8
   for j in range(3):
    side(.61+j*.09,y+.61+height*(j+.35)/3,z+.13+j*.085,.58-j*.12,height*.45,.48-j*.07,9 if j==2 else 0,G='ears',rz=-11)
    if j<2:side(.61+j*.09,y+.62+height*(j+.36)/3,z-.12+j*.11,.31-j*.07,height*.31,.08,8 if not tiny else 6,G='ears',rz=-11)
   if k=='tufts':side(.88,y+1.57,z+.26,.13,.57,.17,4,rz=-20)
  if n=='Sabertooth' or k=='tusks' or drake or lizard:
   size=.96 if k=='fangs' else .65 if k=='tusks' else .28
   for j in range(3):
    side(face*.275+.035*j,y-.3+(.13+j*size*.34)*(1 if k=='tusks' else -1),z-.92-muzzle*.71-j*.075,.24-j*.055,size*.42,.25-j*.04,5,rx=13)
   if drake or lizard:
    for j in range(4):side(.49,y-.35,z-.97-j*.26,.1,.21,.12,5)
  if k in ('horns','antlers','crystal','crown','wide','curl') or f in ('goat','bison') or drake:
   mat=7 if k in ('crystal','crown') or n=='Jadehorn' else 3
   if k=='curl':
    pts=[(s*(.83+j*.05),y+.49+.69*cos(j*.68),z+.23+.66*sin(j*.68)) for j in range(10)]
   elif f=='bison':pts=[(s*.68,y+.54,z),(s*1.46,y+.57,z),(s*1.87,y+1.14,z-.14)]
   else:pts=[(s*.46,y+.63,z),(s*.74,y+1.19,z+.23),(s*1.02,y+1.56,z+.61),(s*1.14,y+2.02,z+1.02)]
   chain(pts,.36,mat,head,.89 if k=='curl' else .74)
   if f=='deer':
    for j in range(2):chain([pts[j+1],(s*(1.31+j*.34),y+1.44+j*.42,z+.16+j*.41),(s*(1.37+j*.33),y+1.85+j*.42,z+.12+j*.41)],.2,mat,head)
  if k in ('ruff','tufts','mane','bib','hood','petals','fins','fangs','spines') or f=='bison':
   for j in range(6):
    side(w*.44+.06*(j%3),y+.43-j*.23,z+.56+j*.12,.54,.6,1.16-j*.063,(7 if k=='mane' else 6 if k in ('fins','petals') else 3) if j%3 else 1,'body',-24+j*8,12)
  if f=='cat':
   for j in range(3):
    side(face*.49,y+.42-.18*j,z-.28+.29*j,.11,.16,.36,9,rx=19)
    side(.31+j*.18,y+.69-j*.08,z+.26,.23,.19,.69,1,rx=9)
   for j in range(4):
    side(.38+j*.12,y+.59-j*.11,z-.76+j*.105,.19,.19,.13,9,rz=25)
    side(w*.4,h+.85,-.93+j*.54,.47,.19,.22,1,'body',0,12,-17)
  if k in ('bands','mask','disks'):
   side(.64,y+.12,z-.72,.74,.77,.15,9 if k!='disks' else 3)
  if k=='spots' or f in ('cat','hound','vulpine') or n in ('RedPanda','Fawn','Hyena'):
   for j in range(9):
    side(w*.5,h+.4-(j%3)*.34,-1.12+(j//3)*.85+rng.uniform(-.13,.13),.07,rng.uniform(.16,.33),rng.uniform(.16,.34),3 if f=='deer' else 1 if j%2 else 9,'body',rng.randint(-18,18))
  for zz in ([.2] if bird else [-.94,.13,1.16] if bug else [-1,1.17]):
   limb=str(s)+':'+str(zz)
   x=w*.39;th=.4 if bird else .27 if bug else .57 if f in ('goat','deer') else .79 if bulk else .66
   rear=zz>0 and not bird; bend=.16 if rear else -.09
   side(x,h*.78,zz,th*1.28,h*.68,th*1.44,0,limb,12 if rear else -8)
   side(x,h*.52,zz+bend,th*.95,h*.4,th,1,limb)
   side(x,h*.33,zz+bend,th*.79,h*.47,th*.83,7 if bird else 2,limb,-13 if rear else 5)
   side(x,.265,zz-.07,th*1.14,.43,th*1.29,9 if hoof else 3,limb)
   for toe in (-1,0,1):
    side(x+toe*th*.31,.146,zz-th*.58,th*.25,.285,th*(1.4 if bird else .55),4 if not bird else 7,limb,9)
   if f=='cat':
    for j in range(3):
     side(x+th*.61,h*.82+j*.25,zz+.06,.084,.145,.68-j*.117,9 if j==0 else 1,limb,rx=14)
    side(x,h*.9,zz,th*1.27,.93,.94,0,limb,rx=16 if rear else -10)
   if n in ('Emberdrake','Jadehorn','Thunderbird','Gargoyle'):
    side(x,h*.53,zz+bend,th*1.03,.16,th*1.08,7,limb)
  if f=='cat' or f=='hound':
   for j in range(4):
    side(w*.495,h+.62-j*.17,-.4+j*.29,.108,.32,.17,9 if j%2 else 1,'body',rx=-14)
  if bird or bug or drake:
   group='wing'+str(s)
   span=1.45 if bird else 2.46 if drake else 1.83
   for j in range(6):
    size=span*(1-j*.085)
    side(.86+size*.45,h+.5-j*.066,-.94+j*.43,size,.23,.56,2 if j<2 else 0 if j<4 else 1,group,0,-17,22 if not bug else 38)
    side(.83+size*.9,h+.5+size*.17-j*.066,-.61+j*.43,.44,.24,.51,6 if j%2==0 else 3,group,0,-17,20)
   if bug:chain([(s*.36,y+.61,z),(s*.64,y+1.24,z-.29),(s*.86,y+1.43,z-.61)],.13,9,head)
   if drake or n=='Eagle':
    for j in range(5):
     side(1.6+j*.21,h+.84+j*.06,.64+j*.165,.31,.22,1.96-j*.16,3 if j%2 else 6,group,-13,29,16)
  if n=='Mantis':chain([(s*.87,h,z+.27),(s*1.46,h+.53,z-.38),(s*1.34,h-.55,z-1.14)],.23,10,'body')
 if shell or k in ('plates','sail','scutes','spines','ice','gilded') or drake:
  for j in range(5):
   Y=h+depth*.49+(.24 if shell else 0)-abs(j-2)*.07
   for s in (-1,0,1):
    box(s*w*.36,Y-abs(s)*.15,-1.29+j*.63,w*.36,.48,.61,9 if j%2 else 1,'body',0,0,-s*23)
    box(s*w*.36,Y+.235-abs(s)*.15,-1.29+j*.63,w*.23,.058,.33,6 if drake or k=='ice' else 2,'body',0,0,-s*23)
   if not shell:box(0,Y+.53,-1.29+j*.63,.26,.87-j*.1,.38,6,'body',27)
 if k=='horn':chain([(0,y+.14,z-1.39),(0,y+.91,z-1.64),(0,y+1.44,z-1.67)],.42,5,head)
 if k in ('plume','crest','sprout','moon','tuft','crown','petals') or n in ('Thunderbird','Jadehorn','Snowshoe'):
  for i2 in range(-2,3):
   box(i2*.2,y+.9-.04*abs(i2),z,.19,.68,.34,7 if i2%2 else 6,head,36,0,-i2*13)
 if n in ('Thunderbird','Sylphid'):
  for j in range(-4,5):
   a=j*.33
   for t in range(6):
    r=.63+t*.54
    box(sin(a)*r,h+.1+cos(a)*r,1.33+t*.21+j*.018,.3+min(t,5-t)*.27,.75,.35,10 if n=='Thunderbird' else 11,'tail',0,0,-math.degrees(a))
    if t in (3,4):
     for q,c in enumerate((7,6,9)):
      box(sin(a)*r,h+.1+cos(a)*r,1.11+t*.21+j*.018-q*.05,.75-q*.22,.63-q*.15,.08,c,'tail',0,0,-math.degrees(a))
 else:
  for j in range(6):
   width=(.93 if f=='vulpine' else .54 if not tiny else .76)*(1-j*.08)
   L=.16 if tiny or f in ('stout','pig') else .42 if lizard or drake or f=='cat' else .32
   box((sin(j*.38)*.49 if f=='cat' else 0),h+.13+sin(j*.36)*.42,length*.45+j*L,width,width,L*1.6,3 if j>=4 else 9 if k=='bands' and j%2 else 0,'tail',-17)
  if k in ('club','lantern'):rounded(0,h+.5,length*.45+5*L,.91,.91,.91,6 if bug else 9,'tail')
 if n in ('Emberdrake','Warthog','Ankylosaur','Buffalo'):
  for j in range(5):
   box(0,h+depth*.47,-1.23+j*.59,w*.72,.37,.61,9,'body',-12)
   box(0,h+depth*.53,-1.23+j*.59,.39,.9-.075*j,.3,6,'body',33)
 if n in ('Jadehorn','Glimmerdrake','SunLion','Gargoyle','Thunderbird'):
  box(0,y-.71,z+.26,face*.92,.27,1.25,7)
  box(0,y-.81,z-.48,.68,.7,.17,7,'body',0,0,45)
  box(0,y-.81,z-.59,.43,.43,.14,11,'body',0,0,45)
 count=traits[i][3]
 for j in range(count):
  box(0,h+depth*.5+.08,-.97+j*.39,.32,.19+.09*(count-j),.32,6 if j%2==0 else 7,'body',24)
 return palette
def signature(i,f,name):
 # Each species has a stable silhouette, even within a single family.
 rng=random.Random(name)
 motif=(i//10+i*3)%6
 wings=f in ('bird','dragon','insect')
 water=f in ('koi','shark','ray','serpent')
 span=rng.uniform(1.22,1.88) if wings else 1
 stretch=rng.uniform(.79,1.23)
 crest=rng.uniform(.62,1.5)
 for j,(g,c,x,y,z,w,h,d,a,b,r) in enumerate(parts):
  if g.startswith('wing'):
   x*=span;w*=span;z+=abs(x)*(.1+.07*motif);d*=stretch
   if motif%2 and abs(x)>2:c=7 if motif==1 else 6
  if g=='tail' or g.startswith('coil'):
   z*=stretch;d*=stretch
   if j%5==0:c=6
  if g=='ears':h*=crest;y+=.25*(crest-1)
  parts[j]=(g,c,x,y,z,w,h,d,a,b,r)
 top=max(y+h/2 for g,c,x,y,z,w,h,d,*_ in parts if g=='head' and abs(x)<.9)
 nose=min(z for g,c,x,y,z,w,h,d,*_ in parts if g=='head')
 for side in [-1,1]:
  if motif in (0,3):
   for k in range(2+motif):
    box(side*(.29+k*.07),top-.27+k*.08,nose+.76+k*.28,.21,crest*(1-k*.13),.32,7 if k==0 else 2,'head',rx=34,rz=-side*25)
  elif motif in (1,4):
   for k in range(3):
    box(side*(.52+.23*k),top-.46-k*.14,nose+.61,.84,.19,crest*.8,6 if k==1 else 2,'head',ry=-side*26,rz=side*(30-motif*8))
  else:
   for k in range(3+motif):
    box(side*(.4+k*.055),top-.18+.15*k,nose+.87+.09*k,.24,.36,.25,7 if k+1==3+motif else 1,'head')
  if water:
   for k in range(2+i//10%5):
    box(side*(.51+.15*k),2.08,.2+k*.25,.17,crest*.54,.61,6 if k%2 else 2,'coil1',rx=43,rz=-side*45)
  elif wings:
   for k in range(3+motif):
    box(side*(1.24+.21*k)*span,2.79+.07*k,.65+.18*k,.51,.17,stretch*(1.65-.12*k),7 if k%3==0 else 2,'wing'+str(side),ry=side*28,rz=side*18)
for i,(n,f,c,size,temper,style,k) in enumerate(catalog):
 parts=[]
 palette=creature(i,n,f,c,k)
 signature(i,f,n)
 sx,sy,sz,count=traits[i]
 parts=[(g,c,round(x*sx/100,3),round(y*sy/100,3),round(z*sz/100,3),round(w*sx/100,3),round(h*sy/100,3),round(d*sz/100,3),*angles) for g,c,x,y,z,w,h,d,*angles in parts]
 roots[n]=assembly(n,palette,((i%10)*(22 if outer else 12),(i//10)*(52 if outer else 14),0),float(size)/100,groups[i//10])
 ids=[records.setdefault(p,len(records)+1) for p in parts]
 models[n]=(palette,ids)
scene['edition']='BEASTBOUND 0.412' if outer else 'BEASTBOUND 0.410'
def lua(v):
 if isinstance(v,(tuple,list)):return '{'+','.join(map(lua,v))+'}'
 return json.dumps(v)
out=['-- Blender motion groups, palette slots and cuboid transforms. See art/expedition.py.','return {parts={']
for record in records:out.append(lua(record)+',')
out+=['},species={']+[n+'='+lua(v)+',' for n,v in models.items()]+['}}']
(shared/('FrontierParts.luau' if outer else 'Voxels.luau')).write_text('\n'.join(out)+'\n')
print('Creature library',len(models),len(records),min(len(m[1]) for m in models.values()),max(len(m[1]) for m in models.values()))
clips['Flight']=[(sin(a)*.19,5*cos(a),3*sin(a),0,0) for a in [j*pi/4 for j in range(9)]]
scene.render.fps=24
tracks={}
start=1
for clip,keys in clips.items():
 scene.timeline_markers.new(clip,frame=start)
 for root in roots.values():
  for obj in root.children:
   group=obj.name.split(' · ')[-1]
   for j,(lift,pitch,roll,jaw,swing) in enumerate(keys):
    frame=start+j*4
    angle=pitch if group in ('head','jaw','eyes','ears') else 0
    if group=='jaw':angle+=jaw
    if ':' in group:
     a,b=map(float,group.split(':'));angle=swing*(1 if a*b>0 else -1)
    pivot=Vector((0,1.35,2.5)) if group in ('head','jaw','eyes','ears') else Vector((0,0,1.7))
    obj.rotation_euler=(-radians(angle),radians(roll),0)
    obj.location=pivot-obj.rotation_euler.to_matrix()@pivot+Vector((0,0,lift))
    if outer and group.startswith('coil'):
     k=int(group[4:])
     obj.location.x+=.115*k*sin(2*pi*j/(len(keys)-1)-k*.52)
    if clip=='Flight' and group.startswith('wing'):
     pivot=Vector((.78*int(group[4:]),0,2.48))
     obj.rotation_euler.y=-int(group[4:])*.85*cos(j*pi/4)
     obj.location=pivot-obj.rotation_euler.to_matrix()@pivot+Vector((0,0,lift))
    elif outer and group.startswith('wing'):
     obj.rotation_euler.y+=int(group[4:])*.45*sin(2*pi*j/(len(keys)-1))
    for prop in ['location','rotation_euler']:obj.keyframe_insert(data_path=prop,frame=frame)
 tracks[clip]=[]
 for t in range(0,4*(len(keys)-1)+1,2):
  scene.frame_set(start+t)
  def child(g):return next(o for o in roots[catalog[7][0] if outer else 'Wolf'].children if o.name.endswith(' · '+g))
  body=child('body');head=child('head')
  def pitch(o):return -math.degrees(o.rotation_euler.x)
  tracks[clip].append([round(x,4) for x in (body.location.z+1.7*(cos(body.rotation_euler.y)-1),pitch(head),math.degrees(body.rotation_euler.y),pitch(child('jaw'))-pitch(head),pitch(child('-1:-1')))])
 start+=len(keys)*4
scene.frame_end=start-4;scene.frame_set(1)
if not outer:(shared/'Motion.luau').write_text('return {\n'+''.join(k+'='+lua(v)+',\n' for k,v in tracks.items())+'}\n')

bpy.ops.wm.save_as_mainfile(filepath=str(here/('Frontier.blend' if outer else 'Wildlife.blend')),compress=True)
