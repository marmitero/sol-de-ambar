import bpy,glob,os
bpy.ops.wm.read_factory_settings(use_empty=True)
rig=None
for f in sorted(glob.glob('raw/SK*.fbx')):
 n=os.path.basename(f)
 i=int(n.split('_')[4][:2])
 if not (('FANT' in n and (10<=i<=21 or i in [22,29,30])) or ('HUMN' in n and (i in (1,2,9,35) or ('BASE_01' in n and i in (3,4,5,6,7,8,36,37)))) or ('CIVL_09' in n and 10<=i<=21)):continue
 bpy.ops.import_scene.fbx(filepath=os.path.abspath(f))
 a=next(o for o in bpy.context.selected_objects if o.type=='ARMATURE')
 if not rig:rig=a
 for o in bpy.context.selected_objects:
  if o.type!='MESH':continue
  m=o.matrix_world.copy()
  o.parent=rig
  o.matrix_world=m
  for mod in o.modifiers:
   if mod.type=='ARMATURE':mod.object=rig
  o.name='Part'+('K' if 'FANT' in n else 'C' if 'CIVL' in n else 'H')+str(i)+'v'+str(int(n.split('_')[3]))
  o.data.materials.clear()
 if a!=rig:bpy.data.objects.remove(a,do_unlink=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('hero.blend'))
