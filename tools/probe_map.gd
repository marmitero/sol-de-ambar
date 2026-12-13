extends SceneTree
class Recorder:
 var size=Vector2(276,214)
 var rects=[]
 var source
 func draw_texture_rect_region(tex,view,src):
  assert(tex.get_size()==Vector2(2624,2304))
  assert(view.size==size)
  source=src
 func draw_rect(area,color,filled=true,width=-1.):rects.append([area,filled,width])
 func draw_colored_polygon(_a,_b):pass
 func draw_string_outline(_a,_b,_c,_d,_e,_f,_g,_h):pass
 func draw_string(_a,_b,_c,_d,_e,_f,_g):pass
func _initialize():call_deferred("run")
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.start(0)
 game.show_marks=false
 for size in [Vector2(276,214),Vector2(640,542)]:
  var r=Recorder.new()
  r.size=size
  var old=game.map
  if size.x==640:game.map=r
  game.paint_atlas(r)
  game.map=old
  var border=r.rects.back()
  print(size," texture ",r.source," filled ",border[1]," width ",border[2])
  if border[1] or border[2]!=2.0 or !Rect2(Vector2.ZERO,game.atlas.get_size()).encloses(r.source):
   quit(1)
   return
 quit()
