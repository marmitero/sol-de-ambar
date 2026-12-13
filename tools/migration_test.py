"""Linux: python migration_test.py /path/to/godot /path/to/Sol.pck"""
import json, os, subprocess,sys,tempfile
from pathlib import Path
def run(root,flag):
 r=subprocess.run([sys.argv[1],"--headless","--main-pack",sys.argv[2],"--",flag],env=dict(os.environ,XDG_DATA_HOME=str(root)),capture_output=True,text=True,timeout=12,check=True)
 assert "ERROR" not in r.stderr+r.stdout,r.stderr
for lv,rank,east in [(1,0,0),(7,3,2),(30,5,4)]:
 with tempfile.TemporaryDirectory() as tmp:
  path=Path(tmp)/'godot/app_userdata/Sol de Âmbar'
  path.mkdir(parents=True)
  old=path/'vale1.json'
  new=path/'perfil.json'
  stats=dict(lv=lv,xp=12,rank=rank,stage=2,kills=1,herbs=4,ore=5,pots=6,gold=313,crystal=8,tonic=9,wins=2,east=east,vault=2)
  profile=dict(stats=stats,style=[1,2,0,1,3,1,0,0],nick="Marmitero")
  original=json.dumps(profile).encode()
  old.write_bytes(original)
  run(tmp,'--qa')
  first=new.read_bytes()
  for repeat in range(2):
   if repeat:new.unlink()
   run(tmp,'--qa')
   assert first==new.read_bytes() and old.read_bytes()==original
  assert [p.read_bytes() for p in path.glob('vale1*.bak')]==[original]
  d=json.loads(first)
  assert d["ana_mastery"]==rank and d["wind_boots"]==(east==4) and d["schema"]==1
  assert d["nick"]==profile["nick"] and d["style"]==profile["style"]
  for k,v in stats.items():
   if k!='rank':assert d['progress'].get(k,d['inventory'].get(k))==v,k
  run(tmp,'--savecheck')
  assert json.loads(new.read_bytes())['inventory']['gold']==314
  assert old.read_bytes()==original
  print('PASS',lv,rank,east)
