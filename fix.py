import numpy as np,json,struct,sys
f=bytearray(open(sys.argv[1],'rb').read());start=struct.unpack_from('<I',f,12)[0]+20
d=json.loads(f[20:start])
def buf(i):
 a=d['accessors'][i];b=d['bufferViews'][a['bufferView']]
 return np.frombuffer(f,{5121:'u1',5123:'u2',5126:'f4',5125:'u4'}[a['componentType']],a['count']*{'VEC3':3,'VEC4':4,'SCALAR':1}[a['type']],start+8+b.get('byteOffset',0)+a.get('byteOffset',0)).reshape(a['count'],-1)
for n in d['nodes']:
 if 'mesh' not in n:continue
 a=d['meshes'][n['mesh']]['primitives'][0]['attributes']
 j=buf(a['JOINTS_0']);w=buf(a['WEIGHTS_0']);p=buf(a['POSITION'])
 names=[d['nodes'][i]['name'] for i in d['skins'][n['skin']]['joints']]
 if "neutral_bone" not in names:continue
 mask=(j==names.index("neutral_bone"))&(w>0)
 if mask.any():
  assert n['name'].startswith(('PartH2v','PartH9v','PartK22v'))
  target='jaw' if n['name'].startswith('PartH9v') else 'head'
  print(n['name'],mask.sum(),target)
  j[mask]=names.index(target)
 assert not np.any((j==names.index("neutral_bone"))&(w>0))
 assert np.allclose(w.sum(axis=1),1,atol=.001)
open(sys.argv[2],'wb').write(f)
