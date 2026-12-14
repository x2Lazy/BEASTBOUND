"""Render a selection of real models at comparable scale."""
import bpy
from mathutils import Vector
from pathlib import Path
here=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(here/'Wildlife.blend'))
s=bpy.context.scene
selection=['Sabertooth','Jadehorn','Thunderbird','Lynx','Emberdrake','Moonhare']
q=Vector((-10,-16,-6)).to_track_quat('-Z','Y')
for root in list(s.objects):
 if root.type!='EMPTY':continue
 if root.name not in selection:
  for o in root.children:o.hide_render=True
  continue
 i=selection.index(root.name)
 root.scale=(1,)*3;root.location=(0,0,0)
 bpy.context.view_layer.update()
 pts=[q.inverted()@(o.matrix_world@v.co) for o in root.children for v in o.data.vertices]
 lo,hi=[Vector([fn(p[j] for p in pts) for j in range(3)]) for fn in (min,max)]
 scale=6.15/max((hi-lo).x,(hi-lo).y)
 root.scale=(scale,)*3
 root.location=q@(Vector((7*(i%3-1),3.45-6.9*(i//3),0))-(hi+lo)*(.5*scale))
bpy.ops.object.camera_add(location=(30,48,18))
cam=bpy.context.object;cam.rotation_euler=q.to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=21.4;s.camera=cam
s.world=bpy.data.worlds.new('Ink');s.world.color=(.014,.022,.044)
s.world.use_nodes=True;s.world.node_tree.nodes.get("Background").inputs[0].default_value=(.008,.015,.036,1)
for direction,power,shade in [((1,2,3),3.6,(1,.91,.82)),((-3,-3,2),5,(.65,.82,1)),((2,-1,0),1.4,(.73,.82,1)),((0,2,-2),.85,(1,.84,.81))]:
 bpy.ops.object.light_add(type='SUN')
 sun=bpy.context.object;sun.rotation_euler=(-Vector(direction)).to_track_quat('-Z','Y').to_euler()
 sun.data.energy=power;sun.data.color=shade;sun.data.angle=.35
s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=True;s.render.resolution_percentage=100
s.render.resolution_x=1320;s.render.resolution_y=880;s.render.filepath=str(here/'Fieldplate.png')
bpy.ops.render.render(write_still=True)
