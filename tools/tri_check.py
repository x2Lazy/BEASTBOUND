"""blender -b scene.blend --python-exit-code 1 -P tools/tri_check.py"""
import bpy,bmesh
from pathlib import Path
dg=bpy.context.evaluated_depsgraph_get()
out=['|Object|Triangles|Dimensions XYZ (studs)|Open or invalid edges|Stray vertices|Material|UV|Result|','|---|---:|---|---:|---:|---|---|---|']
bad=[]
for obj in sorted(bpy.context.scene.objects,key=lambda o:o.name):
 if obj.type!='MESH': continue
 eo=obj.evaluated_get(dg)
 m=eo.to_mesh()
 try:
  m.calc_loop_triangles()
  n=len(m.loop_triangles)
  bm=bmesh.new();bm.from_mesh(m)
  edges=sum(not e.is_manifold or not e.is_contiguous for e in bm.edges)
  stray=sum(not v.link_faces for v in bm.verts)
  ok=5000<=n<=7000 and not edges and not stray and all(f.calc_area()>1e-8 for f in bm.faces) and bm.calc_volume(signed=True)>0
  bm.free()
  if not ok:bad.append(obj.name)
  size=' × '.join('%.2f'%v for v in eo.dimensions)
  out.append(f'|{obj.name}|{n}|{size}|{edges}|{stray}|{", ".join(t.name for t in m.materials if t)}|{m.uv_layers.active.name if m.uv_layers.active else "missing"}|{"Pass" if ok else "FAIL"}|')
 finally:eo.to_mesh_clear()
print('\n'.join(out))
assert len(out)>2 and not bad,bad
p=Path(__file__).resolve().parents[1]/'docs/map_plan.md'
key='## '+Path(bpy.data.filepath).name+' evaluated meshes'
p.write_text(p.read_text().split(key)[0].rstrip()+'\n\n'+key+'\n\n'+'\n'.join(out)+'\n')
