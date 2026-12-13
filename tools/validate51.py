import json,sys,tempfile,subprocess,os
from pathlib import Path
for legacy in [True,False]:
 with tempfile.TemporaryDirectory() as tmp:
  root=Path(tmp)/'godot/app_userdata/Sol de Âmbar'
  root.mkdir(parents=True)
  data=dict(nick='Marmitero',style=[1,2,3,4,0,1,0,1])
  progress=dict(lv=7,xp=5,stage=2,kills=0,wins=1,sigils=7,vault=2,contracts=1,bounty=1,east=4,watch=3)
  inventory=dict(herbs=2,ore=1,gold=234,crystal=3,tonic=2,pots=7)
  if legacy:data.update(stats=dict(**progress,**inventory,rank=4))
  else:data.update(schema=1,inventory=inventory,progress=progress,wind_boots=True,ana_mastery=4)
  old=root/('vale1.json' if legacy else 'perfil.json')
  old.write_text(json.dumps(data))
  for i in range(2):
   result=subprocess.run([sys.argv[1],'--headless','--main-pack',sys.argv[2],'--','--gear'],capture_output=True,text=True,env=dict(os.environ,XDG_DATA_HOME=tmp),timeout=20,check=True)
   print(result.stdout,result.stderr)
   assert 'ERROR' not in result.stderr+result.stdout
   d=json.loads((root/'perfil2.json').read_text())
   assert d['schema']==2 and d['inventory']==inventory and d['progress']==progress and d['wind_boots'] and d['ana_mastery']==4
   assert len(d['gear']['items'])==6 and len(set(item['id'] for item in d['gear']['items']))==6
   if i:assert d==first
   first=d
   assert json.loads(old.read_text())==data
