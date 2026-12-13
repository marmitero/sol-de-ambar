import bpy,os
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
bpy.ops.import_scene.gltf(filepath=os.path.abspath('ual.glb'))
src=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE' and o!=rig)
from mathutils import Quaternion
src.animation_data.use_nla=False
rig.animation_data_create()
pairs=[]
for b in rig.pose.bones:
 s=src.pose.bones.get('Head' if b.name=='head' else b.name)
 if s and b.name!='root':
  rest=lambda a,p:(a.matrix_world@p.bone.matrix_local).to_quaternion()
  pairs.append((b,s,rest(rig,b).inverted()@rest(src,s)))
for a in list(bpy.data.actions):
 name=a.name.split('_Armature')[0]
 if name not in ['Idle','Run','Walk','Attack','Attack2','PickUp','Death','RecieveHit']:continue
 src.animation_data.action=a
 act=bpy.data.actions.new(name)
 rig.animation_data.action=act
 for t in range(round(a.frame_range[1])+1):
  bpy.context.scene.frame_set(t)
  for b,s,c in pairs:
   q=c@s.matrix_basis.to_quaternion()@c.inverted()
   if q.dot(b.rotation_quaternion)<0:q.negate()
   b.rotation_quaternion=q
   b.keyframe_insert('rotation_quaternion',frame=t)
   if b.name=='pelvis':
    b.location=c@s.location*100
    b.keyframe_insert('location',frame=t)
 rig.animation_data.action=None
 tr=rig.animation_data.nla_tracks.new()
 tr.name=name
 tr.strips.new(name,0,act)
 tr.mute=True
for o in list(bpy.context.scene.objects):
 if o!=rig and not o.name.startswith('Part'):bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('game/hero.glb'),export_animation_mode='NLA_TRACKS',export_morph=False,export_materials='NONE')
