extends RefCounted
const C=preload("res://catalog.gd")
const Gear=preload("res://gear.gd")
const VERSION=2
const OLD="user://vale1.json"
const PREVIOUS="user://perfil.json"
const FILE="user://perfil2.json"
var error=""
func fail(msg):
 error=msg
 return {}
func number(x,limit=2147483647):
 return typeof(x) in [TYPE_INT,TYPE_FLOAT] and x>=0 and x<=limit and int(x)==x
func normalize(d):
 if !(d is Dictionary) or !(d.get("nick") is String) or !(d.get("style") is Array) or d.style.size()!=8:return {}
 var legacy=!d.has("schema")
 if !legacy and d.schema!=1 and d.schema!=VERSION:return {}
 var src=d.get("stats" if legacy else "progress")
 var bag=src if legacy else d.get("inventory")
 if !(src is Dictionary) or !(bag is Dictionary) or !src.has("lv"):return {}
 var out={"schema":VERSION,"nick":d.nick,"style":[],"progress":C.PROGRESS.duplicate(),"inventory":C.ITEMS.duplicate()}
 for i in 8:
  if !number(d.style[i],C.STYLE[i]-1):return {}
  out.style.append(int(d.style[i]))
 for field in ["progress","inventory"]:
  var input=src if field=="progress" else bag
  for k in out[field]:
   if !legacy and !input.has(k):return {}
   var v=input.get(k,out[field][k])
   if !number(v,C.LIMITS.get(k,2147483647)):return {}
   out[field][k]=int(v)
 var rank=src.get("rank",0) if legacy else d.get("ana_mastery")
 if !number(rank,5) or out.progress.lv<1:return {}
 out.ana_mastery=int(rank)
 out.wind_boots=out.progress.east==4 if legacy else d.get("wind_boots")
 if typeof(out.wind_boots)!=TYPE_BOOL:return {}
 out.gear=d.get("gear") if d.get("schema")==VERSION else Gear.starter()
 if !Gear.valid(out.gear):return {}
 return out
func read_profile():
 var old=!FileAccess.file_exists(FILE)
 var path=(PREVIOUS if FileAccess.file_exists(PREVIOUS) else OLD) if old else FILE
 if !FileAccess.file_exists(path):return {}
 var d=JSON.parse_string(FileAccess.get_file_as_string(path))
 if !(d is Dictionary) or (path==OLD)==d.has("schema") or (path==FILE and d.get("schema")!=VERSION):return fail("Perfil incompatível. Dados preservados.")
 var out=normalize(d)
 if out.is_empty():return fail("Perfil inválido. Dados preservados.")
 if old:
  var backup=path+"."+FileAccess.get_sha256(path)+".bak"
  if !FileAccess.file_exists(backup):DirAccess.copy_absolute(path,backup)
  if FileAccess.get_sha256(backup)!=FileAccess.get_sha256(path):return fail("Falha ao copiar o perfil antigo.")
  if !write_profile(out):return fail("Não foi possível migrar. Original preservado.")
 return out
func write_profile(data):
 if error!="" or normalize(data).is_empty():return false
 var temp=FILE+".tmp"
 var f=FileAccess.open(temp,FileAccess.WRITE)
 if !f:return false
 var payload=JSON.stringify(data)
 f.store_string(payload)
 f.close()
 if FileAccess.get_file_as_string(temp)!=payload:return false
 if FileAccess.file_exists(FILE) and DirAccess.copy_absolute(FILE,FILE+".bak")!=OK:return false
 return DirAccess.rename_absolute(temp,FILE)==OK
