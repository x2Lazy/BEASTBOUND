"""Blender background entry point. Run once with -- block, then -- final."""
from pathlib import Path
from math import hypot, sin, cos, exp, pi
import re, sys, bpy, bmesh
root=Path(__file__).resolve().parents[1]
final=sys.argv[-1]=='final'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
src=root/'src/shared'
atlas=(src/'Atlas.luau').read_text()
centers=[(int(x),int(z)) for x,z in re.findall(r'x=(-?\d+),z=(-?\d+),(?:level|tint)=',atlas)]
assert len(centers)==14
def fade(x):
 t=min(1,max(0,x))
 return t*t*(3-2*t)
# Stable IDs, with a seeded offset inside each drainage area.
import random
rng=random.Random(4197)
basins=[(x+rng.randrange(-42,43),z+rng.randrange(-55,56)) for x,z in [
 (-510,-1640),(-1230,-1210),(-1020,-588),(-1310,175),(-1040,890),(-580,1510),
 (860,-1650),(1300,-1070),(1040,-228),(1280,550),(710,1060),(1140,1590)]]
def trails(side,z):
 pts=[(-1960,720)]+[(b,abs(a)-230) for a,b in basins if a*side>0]+[(1960,690)]
 for (a,x),(b,y) in zip(pts,pts[1:]):
  if z<=b:
   t=min(1,max(0,(z-a)/(b-a)))
   return round(x+(y-x)*fade(t)+sin(pi*t)**2*(52*sin(z/91)+27*sin(z/47+side)))
 return 690
roads={s:[trails(s,z) for z in range(-2000,2001,8)] for s in [-1,1]}
(src/'Watershed.luau').write_text('return {lakes={'+','.join('{%d,%d}'%v for v in basins)+'},roads={'+','.join('[%d]={'%s+','.join(map(str,roads[s]))+'}' for s in roads)+'}}\n')
def height(x,z):
 d=lambda a,b:hypot(x-a,z-b)
 # Folded north escarpment, southern caldera and a sunken forest between shelves.
 h=11+7*sin(x/104)*cos(z/87)
 for a,b,rx,rz,amplitude in [(-468,-550,228,90,81),(-590,199,104,127,72),(470,-549,230,155,131),(636,-184,87,205,74),(78,-579,108,190,82),(-362,543,182,87,70),(588,86,125,78,59),(-223,-127,72,91,33)]:
  h+=amplitude*exp(-((x-a)/rx)**2-((z-b)/rz)**2)
 h+=51*exp(-((d(400,400)-184)/52)**2)+24*fade((hypot(x,z)-640)/270)
 # Terraced shelves wrap the outer lakes. Flat radial approaches connect both banks.
 side=1 if x>0 else -1
 ax,az=min(basins,key=lambda v:(x-v[0])**2+(z-v[1])**2)
 dx,dz=abs(x)-abs(ax),z-az
 lobe=fade((dx+96)/180)
 lake=hypot(dx,dz)-lobe*(38+29*sin(z/65+x/94)+25*cos(x/58-z/41)+11*sin(x/19+z/31))
 fall=fade((max(abs(x),abs(z))-620)/210)
 h+=fall*(62*exp(-((lake-343)/102)**2)+16*sin(x/101+z/62)+23*cos(z/138))
 h=max(2,h)
 if final:
  h+=min(1,h/42)*(9*sin(x/23+cos(z/28))+5*cos(z/15+x/27)+3*sin(x/9+z/11))
  if z>210 and x<50:h=.72*h+.28*round(h/9)*9
  if x>260 and z< -135:h+=h*.16*abs(sin(x/34+z/42))
 route=min(abs(x) if abs(z)<840 else 999,abs(z) if abs(x)<1090 else 999,abs(x+600) if -840<z<0 else 999,abs(z+300) if 0<x<550 else 999,abs(z-400) if 0<x<550 else 999)
 route=min(route,abs(abs(x)-roads[side][(z+2000)//8]),abs(dz) if -250<dx<-120 else 999)
 if -272<dx<-135:route=min(route,max(0,abs(dz)-32))
 h+=fall*max(0,cos(x/80+sin(z/110))*sin(z/67+x/129))**3*87
 h*=fade((route-12)/86)*fade((d(0,0)-155)/94)
 for i,(a,b) in enumerate(centers):h*=fade((d(a,b)-(84 if i==6 else 45))/65)
 for a,b in [(-494,-202),(532,-440),(-433,438)]:
  h=h*fade((d(a,b)-48)/64)+40*(1-fade((d(a,b)-19)/30))
 water=min(abs(x-226-38*sin(z*.011)-18*sin(z*.023))-17,d(-137,-375)-89,d(254,209)-79,abs(z+365-40*sin((x+137)*.013)-18*sin((x+137)*.025))-10 if -778<x< -135 else 999)
 water=min(water,lake-132)
 edge=max(abs(x)-1460,abs(z)-1860)
 return min(215,round(max(0,h)*fade(water/42)-14*fade((7-water)/17)+88*fade(edge/116)))
def mat(name,h):
 m=bpy.data.materials.get(name)
 if m:return m
 m=bpy.data.materials.new(name);m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF')
 col=tuple((n/255)**2.2 for n in bytes.fromhex(h))+(1,)
 bs.inputs['Base Color'].default_value=col;m.diffuse_color=col
 bs.inputs['Roughness'].default_value=.83
 bs.inputs['Metallic'].default_value=0
 if final:
  noise=m.node_tree.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=7
  coord=m.node_tree.nodes.new('ShaderNodeTexCoord');bump=m.node_tree.nodes.new('ShaderNodeBump')
  bump.inputs['Strength'].default_value=.22;bump.inputs['Distance'].default_value=.07
  for a,b in [(coord.outputs['Object'],noise.inputs['Vector']),(noise.outputs['Fac'],bump.inputs['Height']),(bump.outputs['Normal'],bs.inputs['Normal'])]:m.node_tree.links.new(a,b)
 return m
def mesh(name,v,f,material,loc):
 m=bpy.data.meshes.new(name);m.from_pydata(v,[],f);m.update()
 b=bmesh.new();b.from_mesh(m);bmesh.ops.triangulate(b,faces=list(b.faces),quad_method='FIXED');bmesh.ops.recalc_face_normals(b,faces=list(b.faces));b.to_mesh(m);b.free()
 m.materials.append(material)
 o=bpy.data.objects.new(name,m);o.location=loc
 zone=name.split('_')[0]
 col=bpy.data.collections.get(zone)
 if not col:col=bpy.data.collections.new(zone);scene.collection.children.link(col)
 col.objects.link(o)
 uv=m.uv_layers.new(name='Tile8')
 for poly in m.polygons:
  axis=max(range(3),key=lambda n:abs(poly.normal[n]))
  for li in poly.loop_indices:
   pt=m.vertices[m.loops[li].vertex_index].co
   uv.data[li].uv=tuple(pt[j]/8 for j in range(3) if j!=axis)
 return o
grid={}
for ix in range(8):
 for iz in range(10):
  x,z=ix*400-1600,iz*400-2000
  v=[(i*8,-j*8,height(x+i*8,z+j*8)) for j in range(51) for i in range(51)]
  f=[(a,a+51,a+52,a+1) for a in range(2550) if a%51!=50]
  rim=list(range(50))+list(range(50,2550,51))+list(range(2600,2550,-1))+list(range(2550,0,-51))
  v.extend((v[i][0],v[i][1],-24) for i in rim)
  v.append((200,-200,-24))
  for i,a in enumerate(rim):
   k=(i+1)%200;f.extend([(a,rim[k],2601+k,2601+i),(2601+i,2601+k,2801)])
  zone,color=([('Grove','448985'),('Forest','57854C'),('Ruins','BE7B49')] if ix<4 else [('Peaks','A1B7C5'),('Wilds','DCA750'),('Arena','AD624D')])[0 if iz<4 else 1 if iz<6 else 2]
  obj=mesh(f'{zone}_Terrain_Shelf_{ix}{iz}',v,f,mat(zone,color) if final else mat('Block','868E97'),(x,-z,0))
  for pt in obj.data.vertices:
   a,b,h=pt.co
   if h>-24:grid[x+int(a),z-int(b)]=round(h)
assert len(grid)==200901
rows=['"'+bytes(grid[x,z]+16 for x in range(-1600,1601,8)).hex()+'",' for z in range(-2000,2001,8)]
p=src/'Kingdom.luau'
p.write_text('-- Sampled in Blender by tools/terrain.py. Retain the gameplay site index.\nlocal rows={\n'+'\n'.join(rows)+'\n}\nlocal K='+p.read_text().split('local K=',1)[1])
if final:
 sys.path.insert(0,str(root/"tools"))
 from spires import observatories
 observatories(mesh,mat,root)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'blender'/('Wilds.blend' if final else 'WildsGrey.blend')),compress=True)
