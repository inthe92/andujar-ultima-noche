extends SceneTree
# Export the playable footprint directly from saved Marker3D positions.
const SIZE=Vector2i(1200,1610)
const GOLD=Color("f6c875")
const INK=Color("141923")
const IVORY=Color("fff0d6")
const RED=Color("ff5549")
const BLUE=Color("60c7e6")
const SCALE=6.
const ORIGIN=Vector2(450,763)
var canvas=Control.new()
var l

func _initialize():
 run.call_deferred()

func run():
 var game=preload("res://noche/centro.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 l=game.district
 var viewport=SubViewport.new()
 viewport.size=SIZE
 root.add_child(viewport)
 viewport.add_child(canvas)
 canvas.size=SIZE
 canvas.draw.connect(paint)
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
 await RenderingServer.frame_post_draw
 var output="res://revision/plano-centro.png"
 var error=viewport.get_texture().get_image().save_png(output)
 print(output," · ",error_string(error))
 quit(error)

func project(point):
 return ORIGIN+point*SCALE

func text(s,x,y,size_=22,color_=IVORY):
 canvas.draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,color_)

func symbol(p,color_):
 var points=PackedVector2Array()
 for i in 4:points.append(p+Vector2.UP.rotated(i*PI*.5)*15)
 canvas.draw_colored_polygon(points,INK)
 for i in 4:points[i]=p.lerp(points[i],.67)
 canvas.draw_colored_polygon(points,color_)

func paint():
 canvas.draw_rect(Rect2(Vector2.ZERO,SIZE),INK)
 for i in range(-3,6):
  var x=ORIGIN.x+i*120.
  canvas.draw_line(Vector2(x,125),Vector2(x,1520),Color("202733"),1)
 for i in range(-5,7):
  var y=ORIGIN.y+i*120.
  canvas.draw_line(Vector2(50,y),Vector2(1150,y),Color("202733"),1)
 text("ANDÚJAR    /    ÚLTIMA NOCHE",52,48,20,GOLD)
 text("Centro histórico",50,103,48)
 text("PLANO JUGABLE     ·     01",888,96,20,GOLD)
 canvas.draw_line(Vector2(50,124),Vector2(1150,124),GOLD,2.)
 var t=Transform2D(0.,ORIGIN).scaled_local(Vector2.ONE*SCALE)
 for j in l.rings.size():
  var outline=t*l.rings[j]
  canvas.draw_colored_polygon(outline,Color("d4b895") if j==0 else Color("31313d"))
  outline.append(outline[0])
  canvas.draw_polyline(outline,IVORY,3.,true)
 for edge in l.edges:
  var a=project(l.xy(edge[0]))
  var b=project(l.xy(edge[1]))
  if edge[3]=="corte":
   canvas.draw_line(a,b,RED,10.,true)
  elif edge[3] in ["palacio","san_miguel","capilla","correos","convento","colegio","aulas"]:
   canvas.draw_line(a,b,GOLD,8.,true)
  elif edge[3]=="paso":
   canvas.draw_line(a,b,BLUE,5.,true)
  canvas.draw_circle(a,2.4,IVORY)
 for tree in l.trees:
  var p=project(l.xy(tree[0]))
  var r=tree[1]*1.64
  canvas.draw_circle(p,r+1.5,Color("265343"))
  canvas.draw_circle(p,r,Color("65a264"))
 for p in [[517,518],[508,469]]:
  var q=project(l.xy(l.place(p)))
  canvas.draw_circle(q,11.,Color("397596"))
  canvas.draw_circle(q,8.,BLUE)
 for row in [[503,649,70,194,"Ollerías"],[502,641,70,276,"Ermita de la Cabeza"],[540,611,742,336,"San Juan de Dios"],[571,596,922,437,"Juego Pelotas"],[567,584,958,523,"BBVA"],[531,560,296,591,"El Buen Aroma"],[616,550,973,661,"Caldereros"],[612,535,865,884,"Ollerías"],[486,542,65,737,"Guadalupe"],[503,524,65,830,"Constitución"],[489,501,42,955,"Arco de Correos"],[462,502,44,1022,"Argentina"],[543,532,776,976,"Hoyo"],[550,494,796,1135,"Valenciana"],[561,458,915,1269,"Truco"],[519,468,514,1352,"Jardines"],[496,448,655,1410,"San Miguel Arcángel"],[479,465,385,1449,"Pza. de España"],[478,432,340,1530,"Ayuntamiento"]]:
  var p=project(l.pt(row[0],row[1]))
  var anchor=Vector2(row[2],row[3])
  var other=anchor+Vector2(ThemeDB.fallback_font.get_string_size(row[4],HORIZONTAL_ALIGNMENT_LEFT,-1,22).x,0.)
  var tip=(anchor if p.x<anchor.x else other)+Vector2(0,7)
  canvas.draw_line(anchor+Vector2.DOWN*7,other+Vector2.DOWN*7,Color("8996a9"),1.5,true)
  canvas.draw_line(tip,p,Color("8996a9"),1.5,true)
  canvas.draw_circle(p,3.,INK)
  text(row[4],anchor.x,anchor.y)
 for p in l.GOALS:symbol(project(l.xy(p)),Color("ff9924"))
 symbol(project(l.xy(l.EXIT)),BLUE)
 var start=project(l.xy(l.STARTS[0]))
 canvas.draw_circle(start,12.,INK)
 canvas.draw_circle(start,8.,IVORY)
 text("N",1073,202,24)
 canvas.draw_colored_polygon(PackedVector2Array([Vector2(1082,213),Vector2(1096,253),Vector2(1082,245),Vector2(1068,253)]),GOLD)
 for k in 2:canvas.draw_rect(Rect2(967+k*60,1450,60,8),IVORY if k==0 else GOLD)
 text("0",964,1486,18)
 text("20 m",1063,1486,18)
 canvas.draw_line(Vector2(50,1554),Vector2(1150,1554),GOLD,1)
 canvas.draw_circle(Vector2(58,1584),8,IVORY)
 text("Inicio",78,1591,19)
 symbol(Vector2(200,1584),Color("ff9924"))
 text("Campana",221,1591,19)
 symbol(Vector2(360,1584),BLUE)
 text("Salida",382,1591,19)
 canvas.draw_line(Vector2(487,1584),Vector2(517,1584),RED,9.)
 text("Corte",531,1591,19)
 text("© OpenStreetMap   ·   PNOA IGN   ·   Catastro",775,1591,16,Color("bcc8db"))
