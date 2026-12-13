extends Node3D
const HERO=preload("res://hero.glb")
const HOME=Vector3(0,0,35)
const ZONES=[Vector3(-23,0,14),Vector3(22,0,1),Vector3(-17,0,-20),Vector3(0,0,-43)]
const AREAS=["Prado do Sol","Pedras de Sal","Mata Seca","Santuário"]
const NAMES=["Saqueador","Exilado","Sentinela","Rei sem Sombra","Guardiã de Vidro","Vigia Azul","Regente do Vendaval"]
const GOLD=Color("ffda91")
const Catalog=preload("res://catalog.gd")
const Attributes=preload("res://attributes.gd")
var profile=preload("res://profile.gd").new()
var inventory=preload("res://inventory.gd").new()
var stock=inventory.stock
const Gear=preload("res://gear.gd")
var gear=Gear.starter()
var book
var page
var category=0
var quality=0
var mastery=0
var boots=false
var cam=Camera3D.new()
var ui=CanvasLayer.new()
var hero
var style=[0,2,0,0,0,0,0,0]
var options=["Rosto","Cabelo","Barba","Nariz","Paleta","Traje","Ombreiras","Elmo"]
var counts=Catalog.STYLE
var buttons=[]
var nick
var address
var menu=[]
var hud
var quest
var notice
var prompt
var bag
var map
var life
var power
var yaw=0.0
var zoom=8.3
var pitch=0.57
var free_mouse=false
var pending=[]
var duration=0.0
var hot=[]
var items=[]
var info
var strip
var gathering
var foe
var tonic_time=0.0
var relics=[]
var guardian
var hint
const VAULT=Vector3(29,0,-31)
const ALTARS=[Vector3(-32,0,6),Vector3(33,0,-9),Vector3(-27,0,-31)]
const ICONS=["sword","pulse","bolt","potion","home","flower","ore","gem","flask","coin","star","bag"]
const CAPTIONS=["Ataque","Pulso","Raio","Poção","Vila","Flor solar","Minério","Cristal","Elixir","Ouro","Selos","Mochila"]
var icons=[]

var clock=0.0
var playing=false
var stats=Catalog.PROGRESS.duplicate()
var hp=100.0
var mana=100.0
var cds=[0.0,0.0,0.0,0.0,0.0]
var mobs=[]
var nodes=[]
var blocks=[]
var npcs=[]
var guests={}
var client=false
var network=false
var tick=0.0
var msgtime=0.0
var motion=""
var busy=0.0
var combo=0
var flash=ColorRect.new()
var rng=RandomNumberGenerator.new()
var sound=[]
var palettes=[]
var status=""
var preview=0.0
var scene_cache={}
var tall=[]
func mat(c):
 var m=StandardMaterial3D.new()
 m.albedo_color=c
 return m
func look(h,s):
 for p in h.find_children("*","MeshInstance3D"):
  var key=str(p.name)
  if not key.begins_with("Part"):continue
  var k=key.substr(4,1)
  var z=key.substr(5).split("v")
  var id=int(z[0])
  var v=int(z[1])
  var on=true
  if id==1:on=v==s[0]+1
  elif id==2:on=v==s[1] and !s[7]
  elif id==9:on=v==s[2]
  elif id==35:on=v==s[3]+1
  elif id==22:on=s[7]==1
  elif id in [29,30]:on=s[6]==1
  elif id>=10 and id<=21:on=k==("C" if s[5] else "K")
  p.visible=on
  p.material_override=palettes[s[4]]
func actor(s,pos):
 var h=HERO.instantiate()
 add_child(h)
 h.position=pos
 look(h,s)
 var a=h.get_node("AnimationPlayer")
 for n in ["Run","Idle","Walk"]:a.get_animation(n).loop_mode=Animation.LOOP_LINEAR
 a.play("Idle")
 return h
func anim(h,n,rate=1.0):
 var a=h.get_node("AnimationPlayer")
 a.speed_scale=rate
 if a.current_animation!=n:a.play(n,0.025 if a.current_animation=="PickUp" else 0.12)
func tag(h,t,y,c=GOLD):
 var l=Label3D.new()
 h.add_child(l)
 l.position.y=y
 l.text=t
 l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 l.font_size=30
 l.outline_size=8
 l.modulate=c
 l.pixel_size=0.0028
 l.visibility_range_end=22
 return l
var landscape=[]
func prop(f,pos,scale_to,rot=0.0,r=0.0):
 if !scene_cache.has(f):scene_cache[f]=load("res://"+f+".glb")
 var o=scene_cache[f].instantiate()
 add_child(o)
 o.position=pos
 landscape.append([o,f,pos.x,pos.y,pos.z,rot,scale_to])
 o.rotation.y=rot
 o.scale=Vector3.ONE*scale_to
 if f in ["tree","house","quiver","market","boulder"]:tall.append([o,3.1 if f=="house" else 1.25])
 if f in ["gold","sun","bush","quiver","blue","acacia"]:
  for part in o.find_children("*","MeshInstance3D"):
   part.visibility_range_end=44 if f in ["quiver","acacia"] else 25
   if f not in ["quiver","acacia"]:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 match f:
  "house":solid(pos,1.79,2.12,rot)
  "cart":solid(pos+Vector3(0,0,0.17).rotated(Vector3.UP,rot),0.48,0.86,rot)
  "crate":solid(pos,scale_to*0.08,scale_to*0.08,rot)
  "well":solid(pos,0.7,0.76)
  "market":solid(pos,1.25,1.65)
  "quiver":solid(pos,0.2*scale_to)
  "boulder":solid(pos,1.23*scale_to,1.45*scale_to,rot)
  "tree":solid(pos,0.54)
  "rocks":solid(pos,0.39,0,0,o)
  _:
   if r:solid(pos,r)
 return o
func ground():
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sky=ShaderMaterial.new()
 sky.shader=load("res://day.gdshader")
 sky.set_shader_parameter("clouds",load("res://sky.hdr"))
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("d3e1ee")
 env.ambient_light_energy=0.56
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure=0.96
 env.fog_enabled=true
 env.fog_density=0.003
 env.fog_light_color=Color("a5bccd")
 env.fog_sky_affect=0.12
 cam.environment=env
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-48,-37,0)
 sun.light_energy=1.06
 sun.light_color=Color("fff5e8")
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=36
 var floor_mesh=MeshInstance3D.new()
 add_child(floor_mesh)
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(190,190)
 var m=ShaderMaterial.new()
 m.shader=load("res://vale.gdshader")
 var maps={"campo":"earth","relva":"sparse_grass_diff","trilha":"grass_path_2_diff","n_campo":"aerial_grass_rock_nor_gl","n_relva":"sparse_grass_nor_gl","n_trilha":"grass_path_2_nor_gl"}
 for key in maps:m.set_shader_parameter(key,load("res://"+maps[key]+".jpg"))
 floor_mesh.material_override=m
func world():
 ground()
 rng.seed=812
 for i in 80:
  var edge=i%4
  var d=(floori(i/4.0)-9.5)
  var p=Vector3(81 if edge==0 else -47,-1,d*5.7) if edge<2 else Vector3(d*6.8+17,-1,55 if edge==2 else -58)
  prop("cliff",p,rng.randf_range(3.8,5.5),[PI/2,-PI/2,PI,0][edge])
 for i in 125:
  var p=Vector3(rng.randf_range(-44,44),0,rng.randf_range(-52,47))
  if (abs(p.x)<15 and p.z>18) or p.distance_to(VAULT)<10 or p.distance_to(ZONES[3])<6:continue
  prop("quiver" if i%3==0 else "bush",p,rng.randf_range(0.7,1.3),i)
  for j in 4:
   prop("sun" if i%2 else "gold",p+Vector3(rng.randf_range(-2,2),0,rng.randf_range(-2,2)),1.25,j)
 for i in [-1,1]:
  for j in 3:prop("house",Vector3(i*10,0,27+8*j),2.2,-i*PI/2,3.2)
  prop("tree",Vector3(i*6,0,44),1.2,1,0.8)
 prop("well",Vector3(4,0.5,36),2.1,0,1.2)
 prop("market",Vector3(-5,0,33),2.8,0,1.5)
 prop("cart",Vector3(6,0,30),2,0.5,0.8)
 prop("crate",Vector3(-3,0,33),5,0,0.55)
 for i in 3:
  var h=actor([i%2,4+i,0,i,2,1,0,0],[Vector3(0,0,31),Vector3(-5,0,35.5),Vector3(5,0,32)][i])
  tag(h,["Lia  •  Guia","Ivo  •  Boticário","Ana  •  Ferreira"][i],2.15)
  npcs.append(h)
  solid(h.position,0.29)
 for i in 42:
  var p=Vector3(rng.randf_range(-34,34),0,rng.randf_range(-37,22))
  if i<6:p=Vector3(-5+i*2,0,23-i%2*3)
  if p.distance_to(VAULT)<12:p.x-=16
  for point in ALTARS:
   if p.distance_to(point)<2:p.z+=3
  p=safe_site(p,1.0)
  var h=prop("rocks" if i%2 else "sun",p,2.5 if i%2 else 2.6,i)
  var l=tag(h,"◆  Minério" if i%2 else "✦  Flor solar",1.1/h.scale.x,Color("adffe4"))
  l.pixel_size/=h.scale.x
  nodes.append([h,i%2,0.0])
 for i in 4:
  for j in (1 if i==3 else 5):
   var p=ZONES[i]+Vector3(cos(j*TAU/5),0,sin(j*TAU/5))*(0 if i==3 else 6.5)
   p=safe_site(p,0.8)
   var h=actor([1,0,3,2,3-i,i%2,int(i>0),1],p)
   h.scale=Vector3.ONE*(1.65 if i==3 else 1.02)
   var l=tag(h,NAMES[i],2.2,Color("ffae90"))
   var health=[55,98,155,460][i]
   mobs.append({"h":h,"p":p,"type":i,"hp":health,"max":health,"label":l,"resp":0.0,"cd":0.0,"dest":p,"act":"Idle","hit":0.0})
 expand_world()
 east()
func box(bg,border="746041"):
 var s=StyleBoxFlat.new()
 s.bg_color=Color(bg)
 s.border_color=Color(border)
 s.set_border_width_all(1)
 s.set_corner_radius_all(6)
 s.content_margin_left=12
 s.content_margin_right=12
 return s
func widget(o,x,y,w,h,t="",sz=16):
 ui.add_child(o)
 o.position=Vector2(x,y)
 o.size=Vector2(w,h)
 o.add_theme_font_size_override("font_size",sz)
 if o is Label:
  o.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  o.add_theme_stylebox_override("normal",box("101d24ed"))
  o.add_theme_color_override("font_color",GOLD)
  o.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if o is Button:
  o.add_theme_stylebox_override("normal",box("162e34f5"))
  o.add_theme_stylebox_override("hover",box("345251","ffda91"))
  o.focus_mode=Control.FOCUS_NONE
 if "text" in o:o.text=t
 if !playing:menu.append(o)
 return o
func cycle(i,d):
 style[i]=posmod(style[i]+d,counts[i])
 if i==1:style[7]=0
 refresh()
func refresh():
 look(hero,style)
 for i in 8:
  var v=str(style[i]+1)
  if i in [1,2]:v=str(style[i]) if style[i] else "Sem"
  if i==5:v=["Cavaleiro","Viajante"][style[i]]
  if i>5:v=["Não","Sim"][style[i]]
  buttons[i].text=options[i]+"    ·    "+v
func start(mode):
 if mode:
  var peer=ENetMultiplayerPeer.new()
  var err=peer.create_server(24876,7) if mode==1 else peer.create_client(address.text.strip_edges(),24876)
  if err!=OK:
   address.text="Falha de rede"
   return
  multiplayer.multiplayer_peer=peer
  network=true
  client=mode==2
  multiplayer.peer_disconnected.connect(remove_guest)
  multiplayer.connection_failed.connect(offline)
  multiplayer.server_disconnected.connect(offline)
 for w in menu:w.hide()
 playing=true
 hero.position=HOME
 hero.rotation.y=PI
 hp=maxhp()
 hud=widget(Label.new(),18,16,302,76)
 hud.vertical_alignment=VERTICAL_ALIGNMENT_TOP
 life=widget(ProgressBar.new(),31,49,274,13)
 power=widget(ProgressBar.new(),31,69,274,9)
 for b in [life,power]:
  b.show_percentage=false
  b.add_theme_stylebox_override("fill",box("dd6550" if b==life else "5ac8c2","00000000"))
 quest=widget(Label.new(),905,239,355,90)
 build_bar()
 notice=widget(Label.new(),332,76,560,48,"",14)
 notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 prompt=widget(Label.new(),335,585,610,42)
 prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 build_bag()
 build_book()
 wind_hud=widget(Label.new(),905,407,355,58,"",14)
 dodge=widget(Label.new(),18,622,223,38,"",14)
 warning=widget(Label.new(),409,484,462,46,"",16)
 warning.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 warning.add_theme_stylebox_override("normal",box("772d20fa","ff9b70"))
 warning.hide()
 setup_atlas()
 capture()
 ui.add_child(flash)
 flash.size=Vector2(1280,720)
 flash.color=Color(1,0.12,0,0)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 say(["O vale precisa de você.   M  mapa    •    I  mochila e ajuda","Sala aberta  •  UDP 24876","Conectando ao vale…"][mode])
 save()
var mini
var atlas
var chart_center=Vector2(17,-1.5)
var chart_scale=4.65
var show_marks=true
var dragging=false
const NORTHWEST=Vector2(-65,-73.5)
const SOUTHEAST=Vector2(99,70.5)
func planar(p):
 return Vector2(p.x,p.z)
func setup_atlas():
 atlas=load("res://atlas.jpg")
 mini=widget(Control.new(),984,16,276,214)
 map=widget(Control.new(),320,79,640,542)
 for screen in [mini,map]:
  screen.clip_contents=true
  screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
  screen.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  screen.draw.connect(paint_atlas.bind(screen))
 map.hide()
func map_events(e):
 if e is InputEventKey and e.pressed and !e.echo and e.keycode==KEY_G:
  show_marks=!show_marks
  mini.queue_redraw()
  map.queue_redraw()
 if !map.visible:return
 if e is InputEventMouseMotion and dragging:
  chart_center-=e.relative/chart_scale
  clamp_chart()
 if e is InputEventMouseButton:
  var local=e.position-map.position
  if e.button_index==MOUSE_BUTTON_LEFT:dragging=e.pressed and Rect2(Vector2.ZERO,map.size).has_point(local)
  if !e.pressed:return
  if e.button_index==MOUSE_BUTTON_RIGHT:
   chart_center=Vector2(17,-1.5)
   chart_scale=4.65
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   var anchor=local-map.size*0.5
   var target=chart_center+anchor/chart_scale
   chart_scale=clampf(chart_scale*(1.25 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 0.8),4.65,16.)
   chart_center=target-anchor/chart_scale
   clamp_chart()
 map.queue_redraw()
func clamp_chart():
 var half=map.size*0.5/chart_scale
 chart_center=chart_center.clamp(Vector2(-52,-60)+half,Vector2(86,57)-half)
func caption(screen,p,t,sz,col):
 var font=ThemeDB.fallback_font
 var width=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
 var origin=Vector2(round(p.x-width/2),round(p.y+sz*.34))
 screen.draw_string_outline(font,origin,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color("101a20ed"))
 screen.draw_string(font,origin,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func stamp(screen,p,idx,sz):
 var rect=Rect2(p-Vector2.ONE*sz/2,Vector2.ONE*sz)
 screen.draw_texture_rect(icons[idx],rect.grow(1.4),false,Color("0a1417"))
 screen.draw_texture_rect(icons[idx],rect,false)
func paint_atlas(screen):
 var big=screen==map
 var scale_m=chart_scale if big else 7.0
 var mid=screen.size*0.5
 var center=chart_center if big else planar(hero.position)
 var origin=mid-center*scale_m
 var view=Rect2(Vector2.ZERO,screen.size)
 var src=Rect2((center-mid/scale_m-NORTHWEST)*16.,screen.size*16./scale_m)
 screen.draw_texture_rect_region(atlas,view,src)
 var player=origin+planar(hero.position)*scale_m
 if show_marks:
  if !big or chart_scale>=8.0:
   for n in nodes:
    if !n[0].visible:continue
    var p=origin+planar(n[0].position)*scale_m
    if view.has_point(p):stamp(screen,p,5+n[1],16)
   for m in mobs:
    if m.hp<=0:continue
    var p=origin+planar(m.h.position)*scale_m
    if view.has_point(p):
     screen.draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-4),p+Vector2(5,-4),p+Vector2(0,5)]),Color("701f1b"))
     screen.draw_colored_polygon(PackedVector2Array([p+Vector2(-3,-3),p+Vector2(3,-3),p+Vector2(0,3)]),Color("ff8c67"))
  for i in 3:
   var p=origin+planar(ALTARS[i])*scale_m
   if view.has_point(p):
    stamp(screen,p,10,20)
    if big:caption(screen,p+Vector2(0,18),"Selo "+str(i+1),12,GOLD if stats.sigils&(1<<i) else Color.WHITE)
  if big:
   for row in [[HOME,"Vila do Poço",Vector2(0,-51)],[ZONES[0],AREAS[0],Vector2.ZERO],[ZONES[1],AREAS[1],Vector2.ZERO],[ZONES[2],AREAS[2],Vector2.ZERO],[ZONES[3],AREAS[3],Vector2.ZERO],[VAULT,"Câmara de Vidro",Vector2(0,-20)],[ARENA,"Desfiladeiro Azul",Vector2(-14,0)]]:
    var at=origin+planar(row[0])*scale_m
    if view.has_point(at):caption(screen,at+row[2],row[1],15,Color("fff0cd"))
  for i in 4:
   var p=origin+planar(npcs[i].position if i<3 else GUIDE)*scale_m
   if view.has_point(p) and (!big or chart_scale>=9.):
    caption(screen,p+Vector2(0,-7),["Lia","Ivo","Ana","Nara"][i],12,GOLD)
  if stats.east<4:
   var target=origin+planar(guide_point())*scale_m
   if view.has_point(target):stamp(screen,target,10,21)
 for g in guests.values():
  var pos=origin+planar(g.h.position)*scale_m
  if view.has_point(pos):caption(screen,pos,"◆",16,Color.AQUAMARINE)
 var camera_heading=-yaw
 var aim=PackedVector2Array([player])
 for i in 11:aim.append(player+Vector2.UP.rotated(camera_heading-0.55+i*0.11)*38)
 screen.draw_colored_polygon(aim,Color("fdedab55"))
 var angle=PI-hero.rotation.y
 for border in [true,false]:
  var arrow=PackedVector2Array()
  for v in [Vector2(0,-13),Vector2(9,10),Vector2(0,6),Vector2(-9,10)]:arrow.append(player+v.rotated(angle)*(1.23 if border else 1.0))
  screen.draw_colored_polygon(arrow,Color("10252c") if border else Color("fff5cf"))
 var header=26 if big else 23
 screen.draw_rect(Rect2(0,0,screen.size.x,header),Color("0f252be8"))
 caption(screen,Vector2(mid.x,header*.5),"VALE DO ÂMBAR     /     M  Fechar" if big else "N ↑       "+local_name()+"       M",14 if big else 13,GOLD)
 if big:
  screen.draw_rect(Rect2(0,screen.size.y-26,screen.size.x,26),Color("0f252bef"))
  caption(screen,Vector2(mid.x,screen.size.y-13),"Roda  Zoom     Arraste  Mover     Direito  Restaurar     G  Ícones",13,Color.WHITE)
 screen.draw_rect(view.grow(-1.5),Color("d5ba7a"),false,2.0)
func local_name():
 var best=INF
 var result="Vale do Âmbar"
 for row in [[HOME,"Vila do Poço"],[VAULT,"Câmara de Vidro"],[ARENA,"Desfiladeiro Azul"],[WATCH[1],"Desfiladeiro Azul"],[WATCH[0],"Desfiladeiro Azul"],[WATCH[2],"Desfiladeiro Azul"],[ZONES[0],AREAS[0]],[ZONES[1],AREAS[1]],[ZONES[2],AREAS[2]],[ZONES[3],AREAS[3]]]:
  var d=hero.position.distance_to(row[0])
  if d<best and d<18:
   best=d
   result=row[1]
 return result
func _ready():
 add_child(cam)
 add_child(ui)
 cam.fov=49
 cam.far=150
 for i in 4:
  var m=mat(Color.WHITE)
  m.albedo_texture=load("res://T_Starter_0%dColorMap.png"%(i+1))
  m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  palettes.append(m)
 for key in ICONS:icons.append(load("res://"+key+".svg"))
 world()
 if "--survey" in OS.get_cmdline_user_args():
  set_process(false)
  var objects=[]
  for row in landscape:
   if !nodes.any(func(n):return n[0]==row[0]):objects.append(row.slice(1))
  var file=FileAccess.open("user://terrain.json",FileAccess.WRITE)
  file.store_string(JSON.stringify(objects))
  file.close()
  ui.add_child(flash)
  get_tree().quit()
  return
 landscape.clear()
 hero=actor(style,HOME)
 widget(Label.new(),50,40,370,78,"SOL DE ÂMBAR",36)
 widget(Label.new(),50,124,370,40,"I    /    A última nascente do vale",17)
 nick=widget(LineEdit.new(),50,178,370,42,"Viajante")
 nick.max_length=15
 var loaded_profile=profile.read_profile()
 if profile.error!="":
  set_process(false)
  widget(Label.new(),390,300,600,90,profile.error)
  return
 if !loaded_profile.is_empty():
  gear=loaded_profile.gear
  stats=loaded_profile.progress
  stock.merge(loaded_profile.inventory,true)
  mastery=loaded_profile.ana_mastery
  boots=loaded_profile.wind_boots
  style=loaded_profile.style
  nick.text=loaded_profile.nick
 for i in 8:
  var y=233+i*46
  widget(Button.new(),50,y,45,40,"‹",24).pressed.connect(cycle.bind(i,-1))
  buttons.append(widget(Button.new(),99,y,272,40))
  buttons[i].pressed.connect(cycle.bind(i,1))
  widget(Button.new(),375,y,45,40,"›",24).pressed.connect(cycle.bind(i,1))
 refresh()
 var enter=widget(Button.new(),50,615,370,59,"ENTRAR NO VALE    ›",20)
 enter.add_theme_stylebox_override("normal",box("985228","efb86a"))
 enter.pressed.connect(start.bind(0))
 widget(Label.new(),923,488,313,43,"COOPERATIVO   /   REDE LOCAL",15)
 address=widget(LineEdit.new(),923,537,313,42,"127.0.0.1")
 widget(Button.new(),923,585,153,46,"Hospedar").pressed.connect(start.bind(1))
 widget(Button.new(),1082,585,154,46,"Conectar").pressed.connect(start.bind(2))
 widget(Label.new(),923,637,313,37,"Arraste com botão direito para girar",14)
 for f in [190,470,720,105]:
  var stream=AudioStreamWAV.new()
  stream.format=AudioStreamWAV.FORMAT_16_BITS
  stream.mix_rate=22050
  var data=PackedByteArray()
  data.resize(11024)
  for j in 5512:
   var u=j/5512.0
   data.encode_s16(j*2,int(6500*pow(1-u,3)*sin(TAU*f*u*0.25*(1+0.3*u))))
  stream.data=data
  var player=AudioStreamPlayer.new()
  add_child(player)
  player.stream=stream
  sound.append(player)
 if "--east" in OS.get_cmdline_user_args():east_check()
 if "--stride" in OS.get_cmdline_user_args():stride_check()
 if "--gear" in OS.get_cmdline_user_args():check_gear()
 if "--qa" in OS.get_cmdline_user_args():checks()
 if "--test" in OS.get_cmdline_user_args():test()
 if "--savecheck" in OS.get_cmdline_user_args():
  print("SAVE ",stock.gold, " ",nick.text)
  start(0)
  stock.gold+=1
  save()
  get_tree().quit()
func save():
 if !playing or "--test" in OS.get_cmdline_user_args() or "--qa" in OS.get_cmdline_user_args():return
 if !profile.write_profile({"schema":profile.VERSION,"gear":gear,"progress":stats,"inventory":stock,"ana_mastery":mastery,"wind_boots":boots,"style":style,"nick":nick.text}):
  say("Falha ao salvar. Verifique o espaço disponível.")
func say(t):
 notice.text=t
 msgtime=3.5
func maxhp():return Attributes.life(stats,mastery)
func xp(n):
 stats.xp+=n
 while stats.xp>=stats.lv*65:
  stats.xp-=stats.lv*65
  stats.lv+=1
  hp=maxhp()
  sound[2].play()
  say("Nível %d  •  Vida restaurada e dano aumentado"%stats.lv)
 save()
func action(n,t):
 motion=n
 busy=t
 anim(hero,n)
func interact():
 if pending.size() or busy>0 or dash_time>0:return
 if hero.position.distance_to(GUIDE)<3:
  briefing()
  return
 for i in 3:
  if hero.position.distance_to(ALTARS[i])<2.7:
   if stats.sigils & (1<<i):say("Este selo já está aceso.")
   else:
    stats.sigils |= 1<<i
    stock.crystal+=1
    burst(ALTARS[i],2.8,Color.AQUAMARINE)
    say("Selo recuperado   •   +1 cristal e 30 XP")
    xp(30)
   return
 if hero.position.distance_to(VAULT)<3:
  if stats.sigils!=7:say("Ative os três selos marcados no mapa.")
  elif stats.vault==0:say("Derrote a Guardiã de Vidro e volte ao cofre.")
  elif stats.vault==1:
   stats.vault=2
   stock.gold+=85
   stock.tonic+=2
   say("Coração de vidro   •   +20 de vida máxima, 85 moedas e 2 elixires")
   xp(90)
   hp=maxhp()
  else:say("O Coração de Vidro já é seu.")
  return
 for i in 3:
  if hero.position.distance_to(npcs[i].position)>3:continue
  if i==0:
   if stats.stage==0:
    if stock.herbs<2:say("Lia  •  Traga duas flores solares. Procure ao norte da vila.")
    else:
     stock.herbs-=2
     stats.stage=1
     stock.gold+=20
     say("Lia  •  A água voltou! Siga o caminho até o Prado do Sol.")
     xp(45)
   elif stats.stage==5:
    stats.wins+=1
    stock.gold+=100
    stats.stage=1
    say("O vale floresce!   +100 ouro   •   Nova jornada disponível")
    xp(100)
   else:say("Lia  •  Siga a estrada. Abra o mapa com M para localizar a próxima região.")
  elif i==1:
   if inventory.pay(8):
    stock.pots+=1
    say("Ivo  •  Poção adquirida por 8 moedas.")
   else:say("Ivo  •  Uma poção custa 8 moedas.")
  else:
   if mastery>=5:say("Ana  •  Sua armadura já atingiu o grau máximo.")
   elif stock.ore>=2 and stock.gold>=20:
    mastery+=1
    stock.gold-=20
    stock.ore-=2
    say("Ana  •  Grau %d   /   +10 vida e +5 ataque"%mastery)
   else:say("Ana  •  Preciso de 2 minérios e 20 moedas para reforçar seu traje.")
  save()
  return
 var n=closest_node()
 if n.size():
  pending=n
  var d=n[0].position-hero.position
  if d.length()>0.01:hero.look_at(n[0].position,Vector3.UP,true)
  duration=hero.get_node("AnimationPlayer").get_animation("PickUp").length
  action("PickUp",duration)
  hero.get_node("AnimationPlayer").seek(0,true)
func closest_node():
 var best=[]
 var dist=2.8
 for n in nodes:
  var d=n[0].position.distance_to(hero.position)
  if n[0].visible and d<dist:
   best=n
   dist=d
 return best
func finish_pickup():
 var n=pending
 pending=[]
 if !n[0].visible or hero.position.distance_to(n[0].position)>2.81:return
 n[0].hide()
 n[2]=42
 inventory.gather(n[1])
 sound[1].play()
 say("+1 "+CAPTIONS[5+n[1]])
 xp(7)
func capture():
 dragging=false
 mini.visible=!map.visible
 for section in [hint,wind_hud,quest]:section.visible=!map.visible
 if map.visible:
  chart_scale=4.65
  chart_center=Vector2(17,-1.5)
 var opened=bag.visible or map.visible or free_mouse
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED
func panel(which):
 book.hide()
 if which==0:
  bag.visible=!bag.visible
  map.hide()
 else:
  map.visible=!map.visible
  bag.hide()
 free_mouse=false
 capture()
 update_ui()
func do_action(i):
 if !playing or pending.size() or dash_time>0:return
 match i:
  0,1,2,3:cast(i)
  4:
   if cds[4]<=0:
    hero.position=HOME
    cds[4]=25
    yaw=0
    say("Você retornou à Vila do Poço.")
  5:
   if inventory.craft(0):
    say("Você preparou uma poção.")
    save()
   else:say("Colete duas flores solares para preparar uma poção.")
  6:
   if inventory.craft(1):
    say("Elixir preparado. Use 4 para ativar.")
    save()
   else:say("O elixir pede uma flor solar e um cristal.")
  7:
   if stock.tonic and tonic_time<=0:
    stock.tonic-=1
    tonic_time=45
    mana=100
    burst(hero.position,2,Color.AQUAMARINE)
    say("Elixir ativo por 45 s   •   +30% de dano")
    save()
  8:panel(0)
 update_ui()
func _input(e):
 if playing:map_events(e)
 if e is InputEventMouseMotion:
  if !playing and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):preview+=e.relative.x*0.012
  elif playing and !bag.visible and !map.visible and !free_mouse:
   yaw-=e.relative.x*0.004
   pitch=clamp(pitch+e.relative.y*0.003,0.18,1.23)
 if !playing:return
 if e is InputEventMouseButton and e.pressed and !bag.visible and !map.visible:
  if e.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=max(3.0,zoom-0.65)
  if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=min(14.0,zoom+0.65)
 if e is InputEventKey and e.pressed and !e.echo:
  match e.keycode:
   KEY_E:
    if !bag.visible and !map.visible:interact()
   KEY_P:toggle_book()
   KEY_I:panel(0)
   KEY_M:panel(1)
   KEY_ESCAPE,KEY_TAB:
    free_mouse=false if bag.visible or map.visible else !free_mouse
    bag.hide()
    map.hide()
    capture()
   KEY_Q:evade()
   KEY_R:do_action(4)
   KEY_C:do_action(5)
   KEY_V:do_action(6)
   KEY_1:do_action(1)
   KEY_2:do_action(2)
   KEY_3:do_action(3)
   KEY_4:do_action(7)
func burst(pos,r,c):
 var fx=MeshInstance3D.new()
 add_child(fx)
 fx.position=pos+Vector3.UP*0.15
 fx.mesh=TorusMesh.new()
 fx.mesh.inner_radius=0.92
 fx.mesh.outer_radius=1
 fx.material_override=mat(c)
 fx.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 fx.scale=Vector3.ONE*0.1
 var tw=create_tween()
 tw.tween_property(fx,"scale",Vector3(r,1.8,r),0.32)
 tw.tween_callback(fx.queue_free)
func cast(i):
 if pending.size() or dash_time>0:return
 if cds[i]>0:return
 if i==3:
  if hp>=maxhp() or !stock.pots:return
  stock.pots-=1
  hp=min(maxhp(),hp+75)
  cds[3]=4
  sound[1].play()
  burst(hero.position,1.5,Color.AQUAMARINE)
  save()
  return
 if busy>0.18 or mana<[0,24,35][i]:return
 var targets=[]
 for j in mobs.size():
  var m=mobs[j]
  if m.hp>0 and m.h.position.distance_to(hero.position)<[2.85,5.5,12.0][i]:targets.append(j)
 if !targets.size():
  if i:say("Nenhum inimigo ao alcance.")
  return
 targets.sort_custom(func(a,b):return hero.position.distance_to(mobs[a].h.position)<hero.position.distance_to(mobs[b].h.position))
 var dst=mobs[targets[0]].h.position
 if dst.distance_to(hero.position)>0.01:hero.look_at(dst,Vector3.UP,true)
 combo+=1
 action("Attack" if combo%2 else "Attack2",0.49)
 cds[i]=[0.56,4.0,6.0][i]
 mana-=[0,24,35][i]
 sound[0].play()
 burst(dst if i==2 else hero.position,[1.35,5.5,1.5][i],GOLD if i!=2 else Color.AQUAMARINE)
 var damage=int((Attributes.attack(stats,mastery))*[1,1.7,2.5][i]*(1.3 if tonic_time>0 else 1.0))
 for j in targets:
  if client:
   if connected():request_hit.rpc_id(1,j,i,damage)
  else:hit(j,damage)
  if i!=1:break
func hit(j,d):
 var m=mobs[j]
 if m.hp<=0:return
 m.hp=max(0,m.hp-d)
 m.hit=0.22
 var l=tag(m.h,str(d),2.45,Color.WHITE)
 var tw=create_tween()
 tw.tween_property(l,"position:y",3.3,0.52)
 tw.tween_callback(l.queue_free)
 if !m.hp:
  m.resp=36 if m.type>=3 else 19
  if hero.position.distance_to(m.h.position)<17:reward(m.type)
  for id in guests:
   if guests[id].dest.distance_to(m.h.position)<17:reward.rpc_id(id,m.type)
@rpc("authority","call_remote","reliable")
func reward(t):
 stock.gold+=6+t*4
 stats.bounty+=1
 if stats.bounty>=6:
  stats.contracts+=1
  stats.bounty=0
  stock.gold+=30
  say("Caçada concluída   •   +30 moedas")
 if t==5 and stats.east==1:
  stats.watch+=1
  if stats.watch==3:
   stats.east=2
   say("Os vigias recuaram. Encontre o Regente ao norte do desfiladeiro.")
 if t==6 and stats.east==2:
  stats.east=3
  say("A caravana está livre. Volte a Nara na vila.")
 if t==4 and stats.sigils==7 and !stats.vault:
  stats.vault=1
  say("A Guardiã caiu. Abra o cofre no centro da Câmara.")
 if t<4 and stats.stage==t+1:
  stats.kills+=1
  if stats.kills>=(1 if t==3 else 3):
   stats.stage+=1
   stats.kills=0
   stock.pots+=1
   say("Região libertada  •  +1 poção")
 xp(24+t*13)
@rpc("authority","call_remote","reliable")
func hurt(d):
 hp-=d
 flash.color.a=0.26
 sound[3].play()
 if hp<=0:
  pending=[]
  dash_time=0
  busy=0
  hero.position=HOME
  hp=maxhp()
  yaw=0
  say("Lia trouxe você de volta à vila. Seus itens foram preservados.")
func brains(dt):
 for i in mobs.size():
  var m=mobs[i]
  var h=m.h
  var previous=h.position
  if !client:
   m.cd-=dt
   m.hit-=dt
   if m.hp<=0:
    m.resp-=dt
    m.act="Death"
    if m.resp<=0:
     m.hp=m.max
     h.position=m.p
     m.act="Idle"
   else:
    var victim=1
    var target=hero.position
    for id in guests:
     if h.position.distance_to(guests[id].dest)<h.position.distance_to(target):
      victim=id
      target=guests[id].dest
    var dist=h.position.distance_to(target)
    var chasing=dist<8 and target.distance_to(m.p)<13
    if !m.has("goal") or chasing:
     m.goal=m.p
     m.rest=0.0
     m.leg=i
    if !chasing and h.position.distance_to(m.goal)<0.11:
     m.rest-=dt
     if m.rest<=0:
      m.leg+=1
      var angle=m.leg*2.4+i
      m.goal=safe_site(m.p+Vector3(cos(angle),0,sin(angle))*2.05,0.44)
      m.rest=0.65+0.13*(i%5)
    var dest=target if chasing else m.goal
    if h.position.distance_to(dest)>0.11:
     var delta=dest-h.position
     h.rotation.y=lerp_angle(h.rotation.y,atan2(delta.x,delta.z),min(1.,dt*16.0))
    if !(m.type==6 and strike>0) and chasing and dist<1.9+m.type*0.16 and m.cd<=0:
     m.cd=1.65
     var d=[7,12,17,26,29,16,31][m.type]
     if victim==1:hurt(d)
     else:hurt.rpc_id(victim,d)
    if m.type==6 and strike>0:m.act="Idle" if strike>0.44 else "Attack2"
    elif m.cd>1.01:m.act="Attack"
    elif m.hit>0:m.act="RecieveHit"
    elif h.position.distance_to(dest)>(1.55 if chasing else 0.11):
     var step=min(h.position.distance_to(dest),dt*(3.0 if chasing else 1.16))
     h.position=travel(h.position,h.position.direction_to(dest)*step,false)
     m.act="Run" if chasing else "Walk"
     if !chasing and h.position.distance_to(previous)<step*0.15:
      m.goal=h.position
      m.rest=0.0
    else:m.act="Idle"
  else:
   if m.act in ["Death","Idle","RecieveHit","Attack"] or h.position.distance_to(m.dest)>5:h.position=m.dest
   else:h.position=h.position.lerp(m.dest,min(1.0,dt*12))
  h.visible=m.hp>0 or m.resp>(34 if m.type>=3 else 17)
  m.label.visible=m.hp>0
  m.label.text=NAMES[m.type]+"   "+str(m.hp)+"/"+str(m.max)
  var near=h.position.distance_to(hero.position)<38
  h.visible=h.visible and near
  var player=h.get_node("AnimationPlayer")
  if player.active!=h.visible:player.active=h.visible
  if h.visible:
   var state=m.act
   var rate=1.0
   if state in ["Walk","Run"]:
    var speed=h.position.distance_to(previous)/max(dt,0.0001)
    if speed<0.035:state="Idle"
    else:
     var ref_speed=1.24 if state=="Walk" else 5.1
     rate=clamp(speed/(ref_speed*h.scale.x),0.28,1.9)
     if client:rate=lerp(player.speed_scale,rate,min(1.,dt*9))
   if state!="Death" or h.get_meta("state","")!="Death":anim(h,state,rate)
   h.set_meta("state",state)
func connected():
 return network and multiplayer.multiplayer_peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED
func offline():
 network=false
 client=false
 for id in guests.keys():remove_guest(id)
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 say("Conexão encerrada. Continuando em modo solo.")
func remove_guest(id):
 if guests.has(id):
  guests[id].h.queue_free()
  guests.erase(id)
@rpc("any_peer","call_remote","reliable")
func request_hit(j:int,i:int,d:int):
 var id=multiplayer.get_remote_sender_id()
 if client or !guests.has(id) or j<0 or j>=mobs.size() or i<0 or i>2:return
 var g=guests[id]
 if g.dest.distance_to(mobs[j].h.position)>[4,7,14][i] or clock<g.next[i]:return
 g.next[i]=clock+[0.45,3.7,5.7][i] if i!=1 else clock
 hit(j,clampi(d,1,200))
@rpc("any_peer","call_remote","unreliable_ordered",1)
func sync_player(p:Vector3,r:float,a:String,s:Array,n:String):
 var id=multiplayer.get_remote_sender_id()
 if !p.is_finite() or p.length()>94 or s.size()!=8:return
 if !guests.has(id):
  for i in 8:
   if typeof(s[i])!=TYPE_INT or s[i]<0 or s[i]>=counts[i]:return
  var h=actor(s,p)
  tag(h,n.left(15),2.2,Color.AQUAMARINE)
  guests[id]={"h":h,"dest":p,"next":[0.,0.,0.]}
 guests[id].dest=p
 guests[id].h.rotation.y=r
 if a in ["Idle","Run","Attack","Attack2","PickUp"]:anim(guests[id].h,a)
@rpc("authority","call_remote","unreliable_ordered",2)
func snapshots(data:Array,remaining:float,center:Vector3,size:float):
 strike=remaining
 ring.position=center
 radius=size
 for i in mobs.size():
  var m=mobs[i]
  var v=data[i]
  m.dest=v[0]
  m.h.rotation.y=v[1]
  m.hp=v[2]
  m.act=v[3]
  m.resp=v[4]
func _process(dt):
 clock+=dt
 if !playing:
  hero.rotation.y=preview
  cam.position=HOME+Vector3(-0.52,1.24,2.88)
  cam.look_at(HOME+Vector3(-0.52,0.98,0))
  return
 busy-=dt
 tonic_time=max(0,tonic_time-dt)
 if pending.size() and busy<=0:
  hero.get_node("AnimationPlayer").seek(duration,true)
  finish_pickup()
 gathering.visible=pending.size()>0
 if gathering.visible:gathering.value=100*(1-busy/duration)
 msgtime-=dt
 flash.color.a=max(0,flash.color.a-dt*1.3)
 for i in cds.size():cds[i]=max(0,cds[i]-dt)
 for n in nodes:
  if n[2]>0:
   n[2]-=dt
   if n[2]<=0:
    if n[1]==1 and n[0].position.distance_to(hero.position)<0.85:n[2]=1
    else:n[0].show()
 mana=min(100,mana+dt*6)
 if hero.position.distance_to(HOME)<10:hp=min(maxhp(),hp+dt*12)
 dash_cd=max(0.,dash_cd-dt)
 var dir=move_input()
 var dash_step=min(dash_time,dt)
 if dash_step>0:
  dir=dash_dir
  dash_time=max(0.,dash_time-dt)
 elif pending.size() or bag.visible or map.visible:dir=Vector3.ZERO
 if dir.length()>0:
  var before=hero.position
  hero.position=travel(before,dir*(dash_step*21 if dash_step>0 else dt*(7.2 if Input.is_key_pressed(KEY_SHIFT) else 4.7)),true)
  if busy<=0:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(dir.x,dir.z),min(dt*18,1))
  if hero.position.distance_squared_to(before)<0.0000001:dir=Vector3.ZERO
 if !free_mouse and !bag.visible and !map.visible and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE)):cast(0)
 if busy<=0:
  motion="Run" if dir.length()>0 else "Idle"
  anim(hero,motion,(7.2 if Input.is_key_pressed(KEY_SHIFT) else 4.7)/5.1 if motion=="Run" else 1.0)
 var focus=hero.position+Vector3.UP
 cam.position=focus+Vector3(0,zoom*sin(pitch),zoom*cos(pitch)).rotated(Vector3.UP,yaw)
 cam.look_at(focus)
 var ray=Vector2(cam.position.x-focus.x,cam.position.z-focus.z)
 for entry in tall:
  var offset=Vector2(entry[0].position.x-focus.x,entry[0].position.z-focus.z)
  var t=offset.dot(ray)/ray.length_squared()
  var occluded=t>0.05 and t<1.2 and (offset-t*ray).length()<entry[1]
  entry[0].visible=!occluded
 storm(dt)
 brains(dt)
 for g in guests.values():g.h.position=g.h.position.lerp(g.dest,min(dt*14,1))
 tick-=dt
 if tick<=0:
  tick=0.08
  if connected():
   sync_player.rpc(hero.position,hero.rotation.y,motion,style,nick.text)
   if !client:
    var snap=[]
    for m in mobs:snap.append([m.h.position,m.h.rotation.y,m.hp,m.act,m.resp])
    snapshots.rpc(snap,strike,ring.position,radius)
  update_ui()
func update_ui():
 hud.text="%s   •   Nv. %d    %d/%d"%[nick.text.left(11),stats.lv,hp,maxhp()]
 life.value=100*hp/maxhp()
 power.value=mana
 var t=stats.stage
 var dest=Vector3(0,0,31)
 var task="Leve 2 flores a Lia   •   %d/2"%min(stock.herbs,2)
 if t in [1,2,3,4]:
  dest=ZONES[t-1]
  task=AREAS[t-1]+"   •   "+NAMES[t-1]+"  %d/%d"%[stats.kills,1 if t==4 else 3]
 elif t==5:task="Volte a Lia para receber a recompensa"
 var v=(dest-hero.position).rotated(Vector3.UP,-yaw)
 var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(v.x,-v.z)*4/PI),8)]
 quest.text="A ÚLTIMA NASCENTE     %s  %d m\n%s\nXP   %d / %d     •     %d moedas"%[arrow,v.length(),task,stats.xp,stats.lv*65,stock.gold]
 refresh_bar()
func solid(p,x,z=0.0,angle=0.0,source=null):
 blocks.append([Vector3(p.x,0,p.z),x,z,angle,source])
func correct(p,b,r):
 if b[4]!=null and !b[4].visible:return p
 var q=p-b[0]
 if abs(q.x)>b[1]+b[2]+r or abs(q.z)>b[1]+b[2]+r:return p
 if b[2]==0:
  if q.length_squared()<(b[1]+r)*(b[1]+r):
   return b[0]+(q.normalized() if q.length_squared()>0.00001 else Vector3.RIGHT)*(b[1]+r)
  return p
 q=q.rotated(Vector3.UP,-b[3])
 var nearest=Vector3(clamp(q.x,-b[1],b[1]),0,clamp(q.z,-b[2],b[2]))
 var diff=q-nearest
 if diff.length_squared()>=r*r:return p
 if diff.length_squared()>0.0000001:q=nearest+diff.normalized()*r
 elif b[1]-abs(q.x)<b[2]-abs(q.z):q.x=(b[1]+r)*(1 if q.x>=0 else -1)
 else:q.z=(b[2]+r)*(1 if q.z>=0 else -1)
 return b[0]+q.rotated(Vector3.UP,b[3])
func resolve(p,r):
 for b in blocks:p=correct(p,b,r)
 return p
func safe_site(p,r):
 for i in 10:
  var q=resolve(p,r)
  if p.distance_to(q)<0.001:break
  p=q
 return p
func travel(p,delta,player):
 var steps=maxi(1,ceili(delta.length()/0.18))
 var stride=delta/steps
 for i in steps:
  var t=p+stride
  if player:
   for m in mobs:
    if m.hp>0 and m.h.position.distance_squared_to(t)<2:
     t=correct(t,[m.h.position,0.46 if m.type>=3 else 0.29,0,0,null],0.30)
  t=resolve(t,0.31)
  if t.distance_squared_to(p+stride)>0.00001:t=resolve(t,0.31)
  p=Vector3(clamp(t.x,-40,74),0,clamp(t.z,-51,48))
 return p
func expand_world():
 for i in 3:
  var p=ALTARS[i]
  var altar=prop("crate",p,6.8,i)
  solid(p,0.57,0.57,i)
  var l=tag(altar,"Selo "+str(i+1),0.29,Color.AQUAMARINE)
  l.pixel_size/=6.8
  relics.append(l)
  for j in 6:
   var a=j*TAU/6
   prop("ice",p+Vector3(cos(a),0,sin(a))*1.25,1.6,a)
 for i in 13:
  var a=TAU*i/15+2.18
  prop("boulder",VAULT+Vector3(cos(a),0,sin(a))*9,1.15+i%3*0.22,a)
 var chest=prop("crate",VAULT,7)
 solid(VAULT,0.59,0.59)
 var label=tag(chest,"Cofre de Vidro",0.3,Color.AQUAMARINE)
 label.pixel_size/=7
 for i in 12:
  var p=safe_site(VAULT+Vector3(cos(i*2.4),0,sin(i*2.4))*(4+i%4),0.85)
  var h=prop("ice",p,2.1,i)
  var l=tag(h,"Cristal",0.48,Color.AQUAMARINE)
  l.pixel_size/=2.1
  nodes.append([h,2,0.0])
 var p=VAULT+Vector3(0,0,4)
 guardian=actor([1,7,0,4,1,0,1,0],p)
 guardian.scale=Vector3.ONE*1.43
 var l=tag(guardian,NAMES[4],2.22,Color.AQUAMARINE)
 mobs.append({"h":guardian,"p":p,"type":4,"hp":610,"max":610,"label":l,"resp":0.0,"cd":0.0,"dest":p,"act":"Idle","hit":0.0})
func build_bar():
 for j in 7:
  var id=[0,1,2,3,8,4,11][j]
  var b=widget(Button.new(),250+j*112,630,109,77,"",13)
  b.clip_text=true
  b.icon=icons[id]
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
  b.add_theme_constant_override("icon_max_width",31)
  b.pressed.connect(do_action.bind([0,1,2,3,7,4,8][j]))
  b.tooltip_text=["Alvo próximo • 2,85 m","Área • 5,5 m • 24 energia","Alvo • 12 m • 35 energia","Recupera 75 de vida","Energia cheia e +30% de dano","Retornar à vila","Abrir inventário"][j]
  hot.append(b)
 strip=widget(Label.new(),18,101,302,36,"",14)
 hint=widget(Label.new(),905,336,355,64,"",14)
 foe=widget(Label.new(),459,20,362,48,"",17)
 foe.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 gathering=widget(ProgressBar.new(),475,549,330,17)
 gathering.show_percentage=false
 gathering.add_theme_stylebox_override("fill",box("ffcf77"))
 gathering.hide()
 widget(Label.new(),18,666,223,38,"Tab Cursor  M Mapa  P Itens",14)
func inside(o,x,y,w,h,t="",sz=15):
 widget(o,x,y,w,h,t,sz)
 o.reparent(bag,false)
 return o
func build_bag():
 bag=widget(Panel.new(),18,149,414,472)
 bag.add_theme_stylebox_override("panel",box("0d1c23fa","a08051"))
 info=inside(Label.new(),12,12,390,64,"",16)
 inside(Button.new(),349,21,42,42,"×",22).pressed.connect(panel.bind(0))
 for j in 8:
  var b=inside(Button.new(),12+(j%4)*98,86+floori(j/4.0)*86,96,83,"",13)
  b.clip_text=true
  b.icon=icons[[5,6,7,9,3,8,10,0][j]]
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
  b.add_theme_constant_override("icon_max_width",34)
  b.tooltip_text=["Duas flores rendem uma poção","Ana reforça seu traje com minério e ouro","Encontre na Câmara de Vidro","Use na vila","Clique para beber","Clique para ativar por 45 segundos","Ative os três altares do mapa","Dano básico antes de bônus"][j]
  if j in [4,5]:b.pressed.connect(do_action.bind(3 if j==4 else 7))
  items.append(b)
 inside(Button.new(),12,266,191,50,"C   Fazer poção\n2 flores",14).pressed.connect(do_action.bind(5))
 inside(Button.new(),211,266,191,50,"V   Fazer elixir\n1 flor + 1 cristal",14).pressed.connect(do_action.bind(6))
 inside(Label.new(),12,326,390,132,"WASD   Mover      Shift   Correr      E   Interagir\nMouse   Girar      Roda   Zoom      R   Vila\nEspaço ou clique   Atacar      1 / 2   Habilidades\n3   Poção      4   Elixir      I   Fechar mochila\nM   Mapa      Tab ou Esc   Alternar cursor",14)
 bag.hide()
func refresh_bar():
 var quantities=[stock.herbs,stock.ore,stock.crystal,stock.gold,stock.pots,stock.tonic,(stats.sigils&1)+((stats.sigils>>1)&1)+((stats.sigils>>2)&1),Attributes.attack(stats,mastery)]
 var keys=["Esp.","1","2","3","4","R","I"]
 for j in 7:
  var id=[0,1,2,3,8,4,11][j]
  var timer=[cds[0],cds[1],cds[2],cds[3],tonic_time,cds[4],0][j]
  var extra=[""," · 24"," · 35"," ×"+str(stock.pots)," ×"+str(stock.tonic),"",""][j]
  hot[j].text=keys[j]+"  "+CAPTIONS[id]+extra if timer<=0 else keys[j]+"   %.1f s"%timer
  hot[j].modulate=Color("9affcf") if j==4 and timer>0 else (Color("98a3ac") if timer>0 or (j==1 and mana<24) or (j==2 and mana<35) else Color.WHITE)
 strip.text="Flores  %d    Minério  %d    Cristais  %d"%[stock.herbs,stock.ore,stock.crystal]
 if bag.visible:
  info.text="Maestria de Ana    •    Grau %d / 5\nVitórias %d     Contratos %d     Grupo %d"%[mastery,stats.wins,stats.contracts,guests.size()+1]
  for j in 8:items[j].text=["Flor","Minério","Cristal","Ouro","Poção","Elixir","Selos","Dano"][j]+"  "+str(quantities[j])
 for i in 3:
  relics[i].text="Selo %d   •   %s"%[i+1,"Aceso" if stats.sigils & (1<<i) else "Ativar"]
 var side="Selos de vidro   %d/3    •    M para localizar"%quantities[6]
 if stats.sigils==7:side=["Derrote a Guardiã de Vidro","Abra o cofre na Câmara de Vidro","Coração de vidro   •   +20 de vida"][stats.vault]
 hint.text=side+"\nCaçada   %d/6    •    Prêmio de 30 moedas"%stats.bounty
 var near=12.0
 foe.hide()
 for m in mobs:
  var d=m.h.position.distance_to(hero.position)
  if m.hp>0 and d<near:
   near=d
   foe.text="%s   •   %d / %d    •    %.1f m"%[NAMES[m.type],m.hp,m.max,d]
   foe.show()
 notice.visible=msgtime>0 and !map.visible
 prompt.text=""
 var n=closest_node()
 if n.size():prompt.text="E   /   Coletar "+CAPTIONS[5+n[1]]
 for i in 3:
  if hero.position.distance_to(npcs[i].position)<3:prompt.text=["E   /   Conversar com Lia","E   /   Comprar poção por 8 moedas","E   /   Reforçar equipamento   •   2 minérios e 20 moedas"][i]
  if hero.position.distance_to(ALTARS[i])<2.7:prompt.text="E   /   Examinar selo "+str(i+1)
 if hero.position.distance_to(VAULT)<3:prompt.text="E   /   Abrir cofre de vidro"
 eastern_ui()
 if pending.size():prompt.text="Coletando   •   "+CAPTIONS[5+pending[1]]
 prompt.visible=prompt.text!="" and !bag.visible and !map.visible
 if map.visible:map.queue_redraw()
 else:mini.queue_redraw()

func test():
 for i in 8:
  for j in counts[i]:cycle(i,1)
 start(0)
 bag.show()
 map.show()
 await get_tree().process_frame
 stats.stage=0
 stock.herbs=0
 for i in [0,2]:
  hero.position=nodes[i][0].position
  interact()
  if pending.is_empty():push_error("Coleta não iniciou")
  _process(0.3)
  if pending.is_empty():push_error("Coleta antecipada")
  _process(duration)
 hero.position=npcs[0].position
 interact()
 print("FLORES ",stats.stage)
 for p in ALTARS:
  hero.position=p+Vector3.RIGHT
  interact()
 print("SELOS ",stats.sigils)
 for m in mobs:
  hero.position=m.h.position+Vector3.RIGHT
  busy=0
  cds[0]=0
  cast(0)
  var tries=0
  while m.hp>0 and tries<50:
   busy=0
   cds[0]=0
   cast(0)
   tries+=1
  if m.hp:push_error("Combate falhou")
  brains(0.1)
  update_ui()
 print("FIM ",stats.stage)
 busy=0
 hero.position=VAULT+Vector3.RIGHT
 interact()
 print("COFRE ",stats.vault)
 hero.position=npcs[0].position
 interact()
 print("VITORIAS ",stats.wins)
 await get_tree().create_timer(0.5).timeout
 get_tree().quit()

func checks():
 start(0)
 await get_tree().process_frame
 print("PROFILE ",stock.gold," ",stats.wins," ",stats.lv," ",stats.stage," ",stats.sigils)
 var walk=travel(Vector3(0,0,28),Vector3(0,0,-6),false)
 print("passagem norte ",walk)
 if walk.z>22.1:push_error("saída norte")
 for pair in [[Vector3(0,0,25),0.0,1.55],[Vector3(0,0,-47),0.0,1.55],[Vector3(60,0,-13),0.0,1.6],[Vector3(44,0,34),PI/2,1.45]]:
  for side in [-1,0,1]:
   var p=pair[0]+Vector3(side*1.58*pair[2],0,1.5).rotated(Vector3.UP,pair[1])
   var step=Vector3.FORWARD.rotated(Vector3.UP,pair[1])*3
   var reached=travel(p,step,false)
   print("OPEN ",p," gap ",reached.distance_to(p+step))
   if reached.distance_to(p+step)>0.03:push_error("Obstáculo na passagem")
 if atlas.get_size()!=Vector2(2624,2304):push_error("atlas")
 panel(1)
 var scroll=InputEventMouseButton.new()
 scroll.button_index=MOUSE_BUTTON_WHEEL_UP
 scroll.pressed=true
 scroll.position=map.position+map.size/2
 map_events(scroll)
 if chart_scale<=5 or mini.visible:push_error("zoom")
 await get_tree().process_frame
 panel(1)
 if !mini.visible:push_error("mini")
 for x in [-2.4,2.4]:
  var wall=travel(Vector3(x,0,28),Vector3(0,0,-7),false)
  print("pillar ",wall)
  if wall.z>21.1:push_error("passagem bloqueada")
 for pair in [[Vector3(5,0,27),Vector3(12,0,0)],[Vector3(4,0,40),Vector3(0,0,-8)],[Vector3(6,0,33),Vector3(0,0,-6)],[Vector3(-5,0,29),Vector3(0,0,5)],[Vector3(0,0,35),Vector3(0,0,-6)]]:
  var pos=travel(pair[0],pair[1],false)
  print("block ",pos)
  if pos.distance_to(pair[0]+pair[1])<1:push_error("atravessou")
 for n in nodes:
  var clear=false
  for j in 16:
   var a=j*TAU/16
   var p=n[0].position+Vector3(cos(a),0,sin(a))*1.5
   if p.distance_to(resolve(p,0.31))<0.01:clear=true
  if !clear:push_error("recurso inacessível "+str(n[0].position))
 for n in mobs:
  if n.p.distance_to(resolve(n.p,0.31))>0.01:push_error("spawn em obstáculo "+str(n.p))
 var e=InputEventMouseMotion.new()
 e.relative=Vector2(82,20)
 _input(e)
 if yaw==0 or pitch==0.57:push_error("camera")
 var angle=yaw
 panel(0)
 _input(e)
 if yaw!=angle:push_error("camera no inventário")
 await get_tree().process_frame
 for b in hot+items:
  print(b.text," ",b.size)
  if b.size.x>109:push_error("HUD excede a largura")
 if !hot[4].text.contains("Elixir"):push_error("atalho 4")
 for k in [hud,strip,foe,hint,quest,bag,info,notice,prompt]:print("UI ",k.position," ",k.size)
 panel(0)
 hero.position=nodes[0][0].position+Vector3.BACK
 var start_pos=hero.position
 var count=stock.herbs
 interact()
 var key=InputEventKey.new()
 key.keycode=KEY_W
 key.pressed=true
 Input.parse_input_event(key)
 await get_tree().process_frame
 if !Input.is_key_pressed(KEY_W):push_error("W não registrado")
 cast(1)
 do_action(4)
 interact()
 await get_tree().create_timer(0.44).timeout
 print("LOCK ",hero.position.distance_to(start_pos)," ",motion," ",duration)
 if hero.position!=start_pos or stock.herbs!=count or motion!="PickUp":push_error("deslizou")
 await get_tree().create_timer(0.57).timeout
 print("UNLOCK ",hero.position.distance_to(start_pos)," ",stock.herbs-count)
 if hero.position==start_pos or stock.herbs!=count+1:push_error("coleta")
 key.pressed=false
 Input.parse_input_event(key)
 stock.herbs=3
 stock.crystal=1
 do_action(5)
 do_action(6)
 do_action(7)
 if stock.herbs!=0 or stock.crystal!=0 or tonic_time<=0:push_error("itens")
 print("OK")
 get_tree().quit()
func stride_check():
 ui.add_child(flash)
 set_process(false)
 var m=mobs[0]
 var h=m.h
 var ap=h.get_node("AnimationPlayer")
 var sk=h.find_children("*","Skeleton3D")[0]
 for state in ["Walk","Run"]:
  hero.position=HOME if state=="Walk" else h.position+Vector3(7,0,0)
  var cycles=0
  var last=0.
  var frames=0
  var low=999.
  var high=-999.
  for frame in 180:
   brains(1./60)
   ap.advance(1./60)
   if ap.current_animation==state:
    frames+=1
    var t=ap.current_animation_position
    if t<last:cycles+=1
    last=t
    var foot=(sk.global_transform*sk.get_bone_global_pose(sk.find_bone("foot_l"))).origin.y
    low=min(low,foot)
    high=max(high,foot)
  print(state," frames ",frames," cycles ",cycles," lift ",high-low)
  if cycles<1 or high-low<0.11:push_error("Ciclo incompleto")
 await get_tree().create_timer(0.45).timeout
 get_tree().quit()

const GUIDE=Vector3(4,0,39)
const ARENA=Vector3(60,0,-23)
const WATCH=[Vector3(49,0,30),Vector3(66,0,17),Vector3(54,0,4),Vector3(62,0,-6)]
var wind=[]
var captain
var ring
var strike=0.0
var charge=2.6
var radius=3.6
var dash_time=0.
var dash_cd=0.
var dash_dir=Vector3.ZERO
var wind_hud
var dodge
var warning
func east():
 var guide=actor([1,5,0,5,1,1,1,0],GUIDE)
 guide.rotation.y=PI
 tag(guide,"Nara   •   Cartógrafa",2.12,Color("8cecff"))
 solid(GUIDE,0.29)
 var random=RandomNumberGenerator.new()
 random.seed=406
 for i in 65:
  var p=Vector3(random.randf_range(44,73),0,random.randf_range(-48,46))
  if p.distance_to(ARENA)<12:continue
  if abs(p.x-44)<3 and abs(p.z-34)<3:p.z+=5
  if p.x<47 or p.x>70:
   prop("acacia",p,random.randf_range(0.85,1.35),i)
   solid(p,0.25)
  for j in 5:
   var d=Vector3(random.randf_range(-2,2),0,random.randf_range(-2,2))
   prop("blue",p+d,random.randf_range(1.1,2.0),j)
 for side in [-1,1]:
  for i in 12:
   var pos=Vector3(58+side*(13+random.randf_range(-1.6,1.6)),0,-41+i*7)
   if pos.distance_to(Vector3(44,0,34))<5:continue
   prop("boulder",pos,random.randf_range(0.85,1.42),i)
 for i in 18:
  var x=50 if i%2 else 67
  if i in [2,3,4,5,6]:x=54 if i%2 else 65
  var pos=safe_site(Vector3(x,0,[-44,-39,-27,-26,-22,-21,-19][i] if i<7 else -44+5*i),1.0)
  var kind=i%3
  var h=prop(["sun","rocks","ice"][kind],pos,[2.6,2.5,2.1][kind],i)
  var marker=tag(h,CAPTIONS[5+kind],1.1/h.scale.x,Color.AQUAMARINE)
  marker.pixel_size/=h.scale.x
  nodes.append([h,kind,0.0])
 for j in 14:
  var a=2.1+j*0.40
  var p=ARENA+Vector3(cos(a),0,sin(a))*11
  prop("boulder",p,1.1+0.36*(j%3),a)
  for i in 4:prop("blue",p.lerp(ARENA,0.18+i*0.045),1.7,a+i)
 for i in 5:
  var boss=i==4
  var p=ARENA if boss else WATCH[i]
  var t=6 if boss else 5
  var hp0=840 if boss else 185
  var h=actor([0,3,6,6,1,0,1,1] if boss else [1,6,0,i,1,1,1,0],p)
  h.scale=Vector3.ONE*(1.75 if boss else 1.07)
  var l=tag(h,NAMES[t],2.28,Color("ffad7c"))
  var m={"h":h,"p":p,"type":t,"hp":hp0,"max":hp0,"label":l,"resp":0.0,"cd":0.0,"dest":p,"act":"Idle","hit":0.0}
  mobs.append(m)
  if boss:captain=m
  else:wind.append(m)
 ring=MeshInstance3D.new()
 add_child(ring)
 ring.mesh=TorusMesh.new()
 ring.mesh.inner_radius=0.94
 ring.mesh.outer_radius=1
 ring.material_override=mat(Color("ff4729"))
 ring.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ring.hide()
func briefing():
 match stats.east:
  0:
   stats.east=1
   say("Nara  •  A caravana sumiu. Siga as flores azuis e derrote três vigias.")
   save()
  1:say("Nara  •  Os vigias guardam a estrada leste. Veja o mapa com M.")
  2:say("Nara  •  Enfrente o Regente. Saia do círculo vermelho antes do impacto!")
  3:
   stats.east=4
   boots=true
   stock.gold+=150
   stock.tonic+=3
   xp(180)
   say("Botas do Vento   •   Esquiva a cada 3 s, 150 moedas e 3 elixires")
  4:say("Nara  •  A estrada está livre. Suas Botas do Vento estão equipadas.")
func guide_point():
 if stats.east==1:
  var best=INF
  var goal=WATCH[0]
  for m in wind:
   var dist=hero.position.distance_to(m.h.position)
   if m.hp>0 and dist<best:
    best=dist
    goal=m.h.position
  return goal
 if stats.east==2:return ARENA
 return GUIDE
func eastern_ui():
 var dir=(guide_point()-hero.position).rotated(Vector3.UP,-yaw)
 var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(dir.x,-dir.z)*4/PI),8)]
 var title=["Fale com Nara","Vigias   %d/3"%stats.watch,"Derrote o Regente","Volte a Nara","Botas do Vento equipadas"][stats.east]
 wind_hud.text="DESFILADEIRO AZUL\n"+title+("    %s  %d m"%[arrow,dir.length()] if stats.east!=4 else "")
 dodge.text="Q    Esquiva"+("   %.1f s"%dash_cd if dash_cd>0 else "   •   Pronta")
 if hero.position.distance_to(GUIDE)<3:prompt.text="E   /   Conversar com Nara"
func evade():
 if dash_cd>0 or pending.size() or bag.visible or map.visible:return
 dash_dir=move_input()
 if dash_dir==Vector3.ZERO:dash_dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
 dash_time=0.26
 dash_cd=Attributes.cooldown(boots)
 hero.rotation.y=atan2(dash_dir.x,dash_dir.z)
 busy=0
 burst(hero.position,1.15,Color("80e7fa"))
func move_input():
 return Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
func storm(dt):
 if !client:
  if captain.hp<=0:
   strike=0
   charge=2.6
  elif strike>0:
   strike=max(0.,strike-dt)
   if strike<=0:
    var damage=48 if captain.hp>420 else 59
    if hero.position.distance_to(ring.position)<radius:hurt(damage)
    for id in guests:
     if guests[id].dest.distance_to(ring.position)<radius:hurt.rpc_id(id,damage)
    burst(ring.position,radius,Color.ORANGE_RED)
    charge=3.6 if captain.hp>420 else 2.4
  else:
   var target=hero.position
   for g in guests.values():
    if g.dest.distance_to(captain.h.position)<target.distance_to(captain.h.position):target=g.dest
   if captain.h.position.distance_to(target)<13:
    charge-=dt
    if charge<=0:
     strike=1.65 if captain.hp>420 else 1.3
     radius=3.6 if captain.hp>420 else 4.3
     ring.position=target+Vector3.UP*0.08
 ring.visible=strike>0
 ring.scale=Vector3(radius,2.8,radius)
 warning.visible=ring.visible and hero.position.distance_to(ring.position)<radius
 if warning.visible:warning.text="SAIA DO CÍRCULO   •   %.1f s    /    Q para esquivar"%strike
func east_check():
 if stats.east==4:
  start(0)
  evade()
  print("RELOAD ",stats.east," ",stats.watch," ",dash_cd," ",stock.gold)
  if dash_cd!=3 or stats.watch!=3:push_error("reload")
  await get_tree().create_timer(0.3).timeout
  get_tree().quit()
  return
 start(0)
 set_process(false)
 hero.position=GUIDE+Vector3.RIGHT
 interact()
 for i in 3:
  hero.position=wind[i].h.position+Vector3.RIGHT
  hit(mobs.find(wind[i]),200)
 if stats.east!=2:push_error("vigias")
 hero.position=ARENA+Vector3.BACK*5
 charge=0
 storm(0.1)
 var old=hp
 storm(1.7)
 if hp!=old-48:push_error("impacto")
 captain.hp=410
 yaw=-PI/2
 charge=0
 storm(0.1)
 evade()
 for j in 16:_process(1.0/60)
 storm(1.4)
 if abs(hp-(old-48))>0.001 or ring.visible:push_error("esquiva")
 hit(mobs.find(captain),450)
 hero.position=GUIDE+Vector3.RIGHT
 busy=0
 interact()
 var money=stock.gold
 interact()
 if stats.east!=4 or stock.gold!=money:push_error("recompensa")
 hero.position=Vector3(0,0,28)
 dash_cd=0
 yaw=0
 hero.position.x=2.4
 evade()
 for j in 16:_process(1./60)
 if hero.position.z>22.7:push_error("esquiva bloqueada")
 print("EAST ",stats.east," HP ",hp," Q ",dash_cd," pillar ",hero.position.z)
 await get_tree().create_timer(0.55).timeout
 get_tree().quit()

func build_book():
 book=inside(Panel.new(),0,0,414,472)
 book.add_theme_stylebox_override("panel",box("0b1c24","e3b65c"))
 page=inside(Label.new(),10,10,394,336,"",14)
 page.reparent(book,false)
 for i in 4:
  var b=inside(Button.new(),10+99*i,354,96,40,Gear.RARITY[i],13)
  b.reparent(book,false)
  b.modulate=Color(Gear.COLORS[i])
  b.pressed.connect(select_quality.bind(i))
 for i in 3:
  var b=inside(Button.new(),10+132*i,405,129,48,["‹  Anterior","P   Fechar","Próximo  ›"][i],14)
  b.reparent(book,false)
  b.pressed.connect(turn_page.bind(i-1))
 book.hide()
func toggle_book():
 if bag.visible and book.visible:
  panel(0)
  return
 if !bag.visible:panel(0)
 book.show()
 render_book()
func turn_page(step):
 if !step:toggle_book()
 else:
  category=posmod(category+step,6)
  render_book()
func select_quality(q):
 quality=q
 render_book()
func render_book():
 var lines=["CATÁLOGO    /    %s     %d de 6"%[Gear.SLOTS[category],category+1],""]
 for j in 3:
  var m=Gear.MODELS[category*3+j]
  var value=m[4]+quality*maxi(1,roundi(m[4]*0.25))
  var unit=5 if m[5]==1 else 1
  lines.append(m[1])
  var detail="%s +%d"%[Gear.STAT[m[3]],value]
  if quality:detail+="    •    %s +%d a %d"%[Gear.STAT[m[5]],unit,unit*(quality+1)]
  lines.append(detail)
  lines.append("")
 lines.append("Prévia   •   "+Gear.RARITY[quality])
 for it in gear.items:
  var m=Gear.model(it.model)
  if m[2]==category:
   lines.append("Na mochila   •   "+m[1])
   lines.append("%s  /  %s  /  #%s"%[Gear.RARITY[int(it.tier)],"Vinculado" if it.bound else "Livre",it.id.left(8)])
   break
 page.text="\n".join(lines)
 page.add_theme_color_override("font_color",Color(Gear.COLORS[quality]))
func check_gear():
 start(0)
 toggle_book()
 var batch={"owner":gear.owner,"items":[]}
 for slot in 6:
  category=slot
  for tier in 4:
   select_quality(tier)
   for i in 3:batch.items.append(Gear.make(gear.owner,Gear.MODELS[slot*3+i][0],tier,false))
 if !Gear.valid(JSON.parse_string(JSON.stringify(batch))):push_error("Série inválida")
 batch.items.append(batch.items[0])
 if Gear.valid(batch):push_error("Duplicação")
 print("GEAR ",gear.owner," ",gear.items.size()," ",gear.items[0].id," ",page.size)
 await get_tree().process_frame
 get_tree().quit()
