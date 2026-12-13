extends RefCounted
const SLOTS=["Arma","Torso","Cabeça","Botas","Anel","Amuleto"]
const RARITY=["Comum","Incomum","Raro","Épico"]
const COLORS=["e6e8dd","86dfaa","86c8ff","dda1ff"]
const STAT=["Ataque","Vida","Defesa","Crítico (%)","Energia/s"]
# Chave permanente, título, posição, atributo primário, base, secundário
const MODELS=[
 ["sol","Lâmina do Prado",0,0,4,3],["vento","Arco do Vendaval",0,3,3,0],["luz","Cetro da Aurora",0,4,2,0],
 ["couro","Gibão do Vale",1,1,18,2],["ferro","Couraça de Sal",1,2,5,1],["manto","Manto da Nascente",1,4,2,1],
 ["capuz","Capuz de Linho",2,2,2,1],["elmo","Elmo da Vigília",2,1,14,2],["diadema","Diadema de Vidro",2,3,2,4],
 ["trilha","Botas da Trilha",3,1,10,4],["rocha","Passos de Rocha",3,2,3,1],["brisa","Passos da Brisa",3,4,2,3],
 ["cobre","Anel de Cobre",4,3,2,0],["brasa","Anel de Brasa",4,0,5,3],["eco","Anel dos Ecos",4,4,2,2],
 ["seiva","Gota de Seiva",5,4,1,1],["lume","Lume de Âmbar",5,0,4,4],["lua","Lua do Poço",5,1,20,3]]
static func token():
 return Crypto.new().generate_random_bytes(16).hex_encode()
static func model(code):
 for m in MODELS:
  if m[0]==code:return m
 return []
static func make(owner,code,tier,bound=true):
 var m=model(code)
 if m.is_empty() or tier<0 or tier>3:return {}
 var mods={}
 mods[STAT[m[3]]]=m[4]+tier*maxi(1,roundi(m[4]*0.25))
 if tier:mods[STAT[m[5]]]=randi_range(1,tier+1)*(5 if m[5]==1 else 1)
 return {"id":token(),"owner":owner,"model":code,"tier":tier,"bound":bound,"mods":mods}
static func starter():
 var owner=token()
 var items=[]
 for slot in 6:items.append(make(owner,MODELS[slot*3][0],0))
 return {"owner":owner,"items":items}
static func valid(g):
 if !(g is Dictionary) or !(g.get("owner") is String) or g.owner.length()!=32 or !(g.get("items") is Array):return false
 var ids={}
 for it in g.items:
  if !(it is Dictionary) or it.get("owner")!=g.owner or typeof(it.get("bound"))!=TYPE_BOOL:return false
  if !(it.get("id") is String) or it.id.length()!=32 or ids.has(it.id):return false
  ids[it.id]=true
  var m=model(it.get("model"))
  if m.is_empty() or !(it.get("mods") is Dictionary) or typeof(it.get("tier")) not in [TYPE_INT,TYPE_FLOAT]:return false
  if it.tier!=int(it.tier) or it.tier<0 or it.tier>3:return false
  if it.mods.size()!=(2 if it.tier else 1) or !it.mods.has(STAT[m[3]]):return false
  for k in it.mods:
   var v=it.mods[k]
   if k not in [STAT[m[3]],STAT[m[5]]] or typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v<1 or v>100 or v!=int(v):return false
 return true
