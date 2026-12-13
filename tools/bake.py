import bpy,math,json,os
from mathutils import Matrix
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
templates={}
for name,x,y,z,r,k in json.load(open('terrain.json')):
 if name not in templates:
  bpy.ops.import_scene.gltf(filepath=os.path.abspath('game/'+name+'.glb'))
  bpy.context.view_layer.update()
  group=[(o.data,o.matrix_world.copy()) for o in bpy.context.selected_objects if o.type=='MESH']
  assert group
  templates[name]=group
  for o in list(bpy.context.selected_objects):bpy.data.objects.remove(o,do_unlink=True)
 for data,mat in templates[name]:
  o=bpy.data.objects.new(name,data)
  s.collection.objects.link(o)
  o.matrix_world=Matrix.Translation((x,-z,y))@Matrix.Rotation(r,4,'Z')@Matrix.Scale(k,4)@mat
bpy.ops.mesh.primitive_plane_add(size=2,location=(17,1.5,0))
p=bpy.context.object;p.scale=(82,72,1)
m=bpy.data.materials.new('terrain');m.use_nodes=True
tex=m.node_tree.nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(os.path.abspath('floor.png'))
m.node_tree.links.new(tex.outputs[0],m.node_tree.nodes.get('Principled BSDF').inputs[0])
p.data.materials.append(m)
bpy.ops.object.camera_add(location=(17,1.5,80))
s.camera=bpy.context.object;s.camera.data.type='ORTHO';s.camera.data.ortho_scale=164
s.world=bpy.data.worlds.new('day');s.world.color=(.43,.53,.66)
bpy.ops.object.light_add(type='SUN',rotation=(.62,-.5,0))
sun=bpy.context.object.data;sun.energy=3.1;sun.angle=.14
s.render.engine='CYCLES';s.cycles.use_denoising=False;s.cycles.samples=24;s.cycles.max_bounces=1
s.render.resolution_x=2624;s.render.resolution_y=2304;s.render.resolution_percentage=100
s.render.image_settings.file_format='JPEG';s.render.image_settings.quality=94
s.view_settings.look='AgX - Medium High Contrast'
s.render.filepath=os.path.abspath('game/atlas.jpg')
bpy.ops.render.render(write_still=True)
