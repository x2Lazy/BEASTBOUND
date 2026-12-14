"""Aerial render of the terrain, with regional tree studies and village architecture."""
from pathlib import Path
import bpy
from mathutils import Vector
here=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(here/'Kingdom.blend'))
s=bpy.context.scene
q=Vector((-.18,.5,-.91)).to_track_quat('-Z','Y')
bpy.ops.object.camera_add(location=q@Vector((0,0,3300)))
cam=bpy.context.object;cam.rotation_euler=q.to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=2140
cam.data.clip_end=6000;s.camera=cam
s.world=bpy.data.worlds.new('Sky');s.world.use_nodes=True
s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.065,.095,.16,1)
for direction,power,shade in [((-1,.5,1),4.2,(1,.91,.78)),((2,-1,2),1.4,(.72,.87,1))]:
 bpy.ops.object.light_add(type='SUN')
 sun=bpy.context.object;sun.rotation_euler=(-Vector(direction)).to_track_quat('-Z','Y').to_euler()
 sun.data.energy=power;sun.data.color=shade;sun.data.angle=.14
s.render.engine='CYCLES';s.cycles.samples=4;s.cycles.use_denoising=True;s.render.resolution_percentage=100
s.render.resolution_x=1080;s.render.resolution_y=1010;s.render.filepath=str(here/'Kingdom.png')
bpy.ops.render.render(write_still=True)
