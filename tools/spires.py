"""Carved ring observatories. Shared topology, zone-specific roof profiles and heights."""
from math import sin,cos,pi
import json
def observatories(mesh,mat,root):
 kit=[]
 for j,(name,stone,cap) in enumerate([('Village','446456','FFC666'),('Forest','3A5548','A7D662'),('Grove','22696C','65F7DE'),('Peaks','596878','CDF2FF'),('Ruins','915739','FFB364'),('Wilds','BC7745','FCE291'),('Arena','583743','FF7652')]):
  v=[];faces=[];slots=[]
  def lathe(x,y,H,R,phase):
   # Sixteen carved profiles describe the plinth, torus, neck, cornice and lantern.
   profile=[(0,1),(.025,1),(.04,.9),(.065,.9),(.08,.72),(.12,.72),(.135,.57),(.61,.47),(.63,.59),(.65,.59),(.67,.48),(.72,.48),(.755,.8),(.79,.8),(.82,.67),(.91,.61),(.93,.78),(.95,.78),(1,.11)]
   start=len(v);count=20
   for k,(h,r) in enumerate(profile):
    for i in range(count):
     a=2*pi*i/count+phase
     radius=r*R*(.84 if i%2 and k in [6,7,14,15,18] else 1)
     v.append((x+radius*cos(a),y+radius*sin(a),H*h))
     if k:
      a1=start+(k-1)*count+i;a2=start+(k-1)*count+(i+1)%count
      faces.append((a1,a2,a2+count,a1+count));slots.append(int(k in (3,9,12,15,17)))
   faces.extend([tuple(range(start+count-1,start-1,-1)),tuple(range(len(v)-count,len(v)))]);slots.extend([0,1])
  for i in range(8):
   a=i*pi/4
   lathe(cos(a)*12,sin(a)*12,18+4*j+(9+2*j)*cos(a*(1+j%3)+j),2.85,a)
  o=mesh(name+'_Ruin_Orrery_A',v,faces,mat(name+'Basalt',stone),(0,0,0))
  o.data.materials.append(mat(name+'Inlay',cap))
  triangles=[]
  for f in o.data.polygons:
   levels=[(i%380)//20 for i in f.vertices]
   f.material_index=int(max(levels) in (3,9,12,15,17))
   triangles.append([i+1 for i in f.vertices]+[f.material_index+1])
  if j==0:common=triangles
  assert len(common)==len(triangles)
  kit.append([stone,cap,[round(z,3) for x,y,z in v[::20]]])
  o.location=(2000+j*40,0,0)
 # Export unique radial offsets once. Blender +Y is Roblox -Z.
 data=[[[round(x,3),round(-y,3)] for x,y,z in v],common,kit]
 def lua(t):return '{'+','.join(map(lua,t))+'}' if isinstance(t,list) else json.dumps(t)
 p=root/'src/client/Observatories.luau'
 p.write_text('-- Generated from the triangulated Blender kit.\nreturn '+lua(data)+'\n')
