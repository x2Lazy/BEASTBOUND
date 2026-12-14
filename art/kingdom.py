"""Generate the playable relief, regional wayhouses and an editable landscape scene."""
from pathlib import Path
code=(Path(__file__).parent/'expedition.py').read_text()
exec(code[:code.index('for i,(n,f,c,size,temper,style,k)')])
from mathutils import noise
scene.name='The Seven Reaches'
atlas=(shared/'Atlas.luau').read_text()
camps=[(name,int(x),int(z),h) for name,x,z,h in re.findall(r'name="([^"]+)",x=(-?\d+),z=(-?\d+),tint="(\w+)"',atlas)]
zones=[(int(x),int(z)) for x,z in re.findall(r'x=(-?\d+),z=(-?\d+),level=',atlas)]
assert len(camps)==len(zones)==7
def fade(x):
 x=max(0,min(1,x));return x*x*(3-2*x)
def region(x,z):
 if x*x+z*z<12100:return 0
 if x>180:return 3 if z< -135 else 6 if z>220 else 5
 return 2 if z< -146 else 4 if z>180 else 1
def terrain(x,z):
 def dist(a,b):return math.hypot(x-a,z-b)
 def n(span):return noise.noise(Vector((x/span,z/span,.68)),noise_basis='PERLIN_ORIGINAL')
 river=abs(x-226-38*sin(z*.011)-18*sin(z*.023))-17
 stream=abs(z+365-40*sin((x+137)*.013)-18*sin((x+137)*.025))-10 if x< -135 else 1e4
 water=min(river,dist(-137,-375)-89,dist(254,209)-79,stream)
 path=min(abs(x),abs(z),abs(z+300) if 0<x<520 else 1e4,abs(z-400) if 0<x<520 else 1e4,abs(x+600) if z<0 else 1e4)
 h=16+27*n(164)+7*n(63)+4*n(27)
 h+=fade((x-220)/270)*fade((-z-130)/235)*(65+54*n(105)+18*n(45))
 for a,b,r,v in [(-510,-508,205,79),(-363,550,136,49),(-580,200,143,64),(620,-540,205,98),(500,600,170,70),(515,174,144,39),(140,-556,144,49)]:
  h+=v*fade(1-dist(a,b)/r)
 h+=78*fade((max(abs(x),abs(z))-664)/110)
 h=max(1,h)*fade((dist(0,0)-155)/95)*fade((path-9)/65)
 for j,(a,b) in enumerate(zones[1:]):h*=fade((dist(a,b)-(69 if j==5 else 27))/50)
 for _,a,b,_ in camps:h*=fade((dist(a,b)-38)/38)
 for a,b in [(-494,-202),(532,-440),(-433,438)]:h=h*fade((dist(a,b)-48)/45)+39*(1-fade((dist(a,b)-20)/26))
 if water<32:h=h*fade(water/32)-15*fade((6-water)/17)
 return round(h),water,path
def lua(a):return '{'+','.join(map(lua,a))+'}' if isinstance(a,(tuple,list)) else json.dumps(a)
N=201
verts=[];faces=[];slots=[];lakes=[]
for j in range(N):
 for i in range(N):
  x,z=i*8-800,j*8-800
  h,water,path=terrain(x,z);idx=len(verts)
  verts.append((x,-z,h))
  if i and j:
   face=(idx-N-1,idx-1,idx,idx-N)
   faces.append(face)
   slots.append(7 if h>93 else 8 if h>46 else 9 if water<5 else 10 if path<8 else region(x,z))
   if water<3:lakes.append(face)
def surface(name,pts,polys,palette,indices):
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(pts,[],polys)
 for c in palette:mesh.materials.append(material(c))
 if indices:mesh.polygons.foreach_set('material_index',indices)
 mesh.update();obj=bpy.data.objects.new(name,mesh);scene.collection.objects.link(obj)
 return mesh
land=surface('Kingdom • 8 stud survey',verts,faces,['9BAC68','5D9054','389078','809795','C69C6A','B5A553','A75D43','DEECF2','6E717C','DBC499','BA8A53'],slots)
surface('Watercourses',[(x,y,-2) for x,y,h in verts],lakes,['368BB7'],[])
rows=[bytes(round(land.vertices[j*N+i].co.z)+16 for i in range(N)).hex() for j in range(N)]
sites=[]
for i,(name,x,z,tint) in enumerate(camps):
 x+=18;z+=14
 parts=[]
 palette=['302938','714731','C48247','EEC26B','FDE6AE',tint,mix(tint,'16232B',.66),'FFCB66','585462','89848A']
 for s in [-1,1]:
  for j in range(3):
   box(s*6,.21+j*.52,0,3.4-j*.45,.55,3.3-j*.5,8+j%2,'Plinth')
  box(s*6,5.3,0,1.35,8.4,1.42,1,'Post')
  for y in (1.7,2.2,7.7,8.65):box(s*6,y,0,1.72,.26,1.75,3 if y!=7.7 else 6,'Trim')
  box(s*4.84,7.72,0,.65,4.2,.73,2,'Brace',0,0,s*-38)
  box(s*6,4.92,-.79,1.22,4.82,.16,5,'Pennant')
  box(s*6,4.63,-.91,.78,.78,.12,4,'Pennant',0,0,45)
  box(s*7.84,8,0,.14,2.5,.14,3,'Lantern')
  box(s*7.84,6.35,0,1.02,1.33,1.03,7,'Lantern')
  for y in [5.6,7.1]:box(s*7.84,y,0,1.29,.23,1.31,0,'Lantern')
  for j in range(3):
   box(0,10+j*.81,s*(2.66-j*1.13),19.9-j*1.5,.53,1.69,6 if j%2==0 else 5,'Roof',s*30)
  box(s*9.14,10.38,0,2.9,.48,6.6,6,'Eaves',0,0,s*18)
  box(s*8.6,12.56,0,1.92,.36,.64,3,'Trim',0,0,s*28)
 box(0,9,0,18.5,.83,1.93,1,'Lintel')
 box(0,9.39,-1.04,17.52,.16,.14,3,'Lintel')
 box(0,12.12,0,16.2,.53,.86,3,'Ridge')
 box(0,10,-3.26,2.76,2.76,.54,3,'Seal',0,0,45)
 box(0,10,-3.58,2.23,2.23,.25,0,'Seal',0,0,45)
 for j in range(i+1):box((j-i/2)*.27,10,-3.76,.14,1.48-abs(j-i/2)*.28,.18,5,'Seal')
 box(0,.05,0,11.3,.3,3.15,9,'Threshold')
 assembly(name+' • archive',palette,(x,-z,0),1,scene.collection)
 sites.append((x,z,palette,parts))
 parts=[]
 rng=random.Random(409+i)
 for j in range(148):
  a,b=x+rng.uniform(-214,214),z+rng.uniform(-214,214)
  if region(a,b)!=i or math.hypot(a,b)<100:continue
  h,water,path=terrain(a,b)
  if path<12 or water<7 or math.hypot(a-x,b-z)<34:continue
  height=rng.uniform(9,29)
  box(a,h+height*.32,b,2.8,height*.72,2.8,1,'Wood')
  for k in range(3):
   r=(.78-k*.19)*height
   box(a,h+height*(.51+k*.21),b,r,height*.36,r,6 if k<2 else 5,'Leaves',0,k*22)
 if parts:assembly(name+' • canopy study',palette,(0,0,0),1,groups[min(i,5)])
# Oakheart's public square, clock faces, timber eaves and the seven beacon settings.
parts=[]
palette=['253238','6C4637','B65B3F','F2BA5A','FFDD99','269686','16515E','77EFDF','455567','92948B']
for s in (-1,1):
 for j in range(4):
  for d in (-1,1):
   box(0,15+j*.79,s*49+d*(4-j*1.1),33-2*j,.67,1.76,5 if j%3==1 else 6,'High road',d*29)
 box(0,18.15,s*49,27,.56,.82,3,'High road')
 for d in (-1,1):
  box(d*13.88,18.68,s*49,2.98,.5,.88,3,'High road',0,0,d*30)
  box(d*12.4,9,s*49,1.65,1.65,.32,3,'Banner',0,0,45)
  box(d*12.4,9,s*49,.95,.95,.51,5,'Banner',0,0,45)
  for k in (-1,1):
   box(d*10,12.6,s*49+k*1.08,2.6,.53,.41,3,'High road')
   box(d*7.78,12.3,s*49+k*.55,.68,5.56,.74,1,'High road',0,0,d*47)
  for j in range(7):
   x,z=32*d,s*32
   if j==0:box(x,1.04,z+7.99,18.4,.41,.48,1,'Beams')
   box(x+(j-3)*2.82,5.55,z+8.15,.39,10.8,.44,1,'Beams')
  for j in range(3):
   box(x+(j-1)*5.6,5.88,z+8.45,3.16,4.3,.38,6,'Glass')
   box(x+(j-1)*5.6,5.88,z+8.68,2.66,3.68,.29,4,'Glass')
   box(x+(j-1)*5.6,5.88,z+8.86,.31,3.71,.24,0,'Glass')
   box(x+(j-1)*5.6,5.88,z+8.86,2.7,.24,.24,0,'Glass')
  for k in (-1,1):
   for j in range(4):
    box(x+k*(1.62+j*2.66),16.1-j*1.28,z,3.13,.4,19.22,2 if j%2 else 1,'Tiles',0,0,-k*26)
   box(x,13.04,z+k*8.64,2.8,2.8,.52,3,'Clock',0,0,45)
   box(x,13.04,z+k*8.92,2.27,2.27,.26,6,'Clock',0,0,45)
   box(x,13.04,z+k*9.08,1.27,1.27,.26,4,'Clock',0,0,45)
  box(x,17.02,z,.96,.46,20,3,'Tiles')
  box(x+5,18,z+4,2.95,.66,2.95,8,'Chimney')
 for j in range(7):
  for d in (-1,1):
   box(d*8.17,.126,s*(15+j*5.1),.37,.09,4.62,3,'Boulevard')
   box(d*8.17,.13,s*(12.45+j*5.1),.56,.1,.56,5,'Boulevard',0,45)
for i,(x,z) in enumerate(zones):
 x-=4;z-=4
 for j in range(4):
  box(x,1+j*1.52,z,2.61,.35,2.61,3 if j in (0,3) else 8,'Beacons')
 for k in (-1,1):
  box(x+k*1.71,6.45,z,.39,3.61,.54,3,'Beacons',0,0,-k*28)
  box(x+k*2.47,8.44,z,.48,1.35,.48,5,'Beacons',0,0,k*14)
  box(x,3.16,z+k*1.03,.95,.95,.24,3,'Beacons',0,0,45)
  box(x,3.16,z+k*1.17,.62,.62,.15,7,'Beacons',0,0,45)
 box(x,6.07,z,3.06,.4,3.06,8,'Beacons')
assembly('Oakheart • architecture',palette,(0,0,0),1,scene.collection)
details=(palette,parts)
# Blocking for the map overview. These pieces already exist as native Studio structures.
parts=[]
for d in [-1,1]:
 for s in [-1,1]:box(s*32,5,d*32,18,11,16,4,'Town')
for z in [-300,0,400]:
 x=226+38*sin(z*.011)+18*sin(z*.023)
 box(x,1,z,93,2,16,1,'Bridge')
 for s in [-1,1]:box(x,4,z+s*8,93,1,1,3,'Bridge')
for x,z in zones:box(x,2,z,10,6,10,8,'Stone')
assembly('Existing structures • context',palette,(0,0,0),1,scene.collection)
out=['-- Blender terrain and archive sites. Generated by art/kingdom.py.','local rows={']+[lua(row)+',' for row in rows]+['}','local K={details='+lua(details)+',sites='+lua(sites)+'}']
out.append("""local grid={}
for i,row in ipairs(rows) do
 local line=table.create(201)
 for j=1,201 do line[j]=tonumber(row:sub(2*j-1,2*j),16)-16 end
 grid[i]=line
end
function K.height(x,z)
 local u,v=math.clamp(x/8+101,1,200.9999),math.clamp(z/8+101,1,200.9999)
 local i,j=math.floor(u),math.floor(v)
 local a,b=grid[j],grid[j+1]
 return (a[i]+(a[i+1]-a[i])*(u-i))*(1-v+j)+(b[i]+(b[i+1]-b[i])*(u-i))*(v-j)
end
return K""")
(shared/'Kingdom.luau').write_text('\n'.join(out)+'\n')
bpy.ops.wm.save_as_mainfile(filepath=str(here/'Kingdom.blend'),compress=True)
