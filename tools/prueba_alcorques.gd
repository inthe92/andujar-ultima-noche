extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var datos=level.alcorques_urbanos
 check(datos.alcorques>=35 and datos.hojas>180,"Alcorques y hojas colocados")
 check(datos.alcorques+datos.jardineras+datos.sin_espacio==level.trees.size()+2,"Inventario completo de árboles")
 for row in level.posiciones_alcorques:
  var p:Vector3=row.p;var u:Vector3=row.eje;var n=u.cross(Vector3.UP)
  for a in [-1,0,1]:
   for b in [-1,0,1]:
    var q=p+(u*a+n*b)*float(row.radio)
    check(not level.aceras.en_carril(Vector2(q.x,q.z)),"No invade el asfalto")
  for paso in level.aceras.cruces:check(p.distance_to(paso.p)>2.5,"Sin invadir pasos")
 for tex in ["alcorque_tierra","alcorque_piedra","alcorque_hojas"]:
  check(g.city.material.has(tex),"Material "+tex)
 print("ALCORQUES · ",datos," · ",errores," fallos")
 if DisplayServer.get_name()=="headless":quit(errores);return
 var candidates=level.posiciones_alcorques.duplicate()
 candidates.sort_custom(func(a,b):return a.p.distance_squared_to(Vector3(-8.65,0,-87.28))<b.p.distance_squared_to(Vector3(-8.65,0,-87.28)))
 var views=[]
 for row in candidates:
  var p:Vector3=row.p
  var q=level.reachable.filter(func(v):return v.distance_to(p)>2.2 and v.distance_to(p)<4.4 and level.visible(v+Vector3.UP*1.1,p.move_toward(v,.30)+Vector3.UP*.13) and not level.blocked(v,.24))
  if q.is_empty():
   for angle in range(16):
    var at=p+Vector3(cos(angle*TAU/16.),0.,sin(angle*TAU/16.))*2.7
    at.y=0.
    if not level.blocked(at,.24) and level.visible(at+Vector3.UP*1.1,p.move_toward(at,.30)+Vector3.UP*.13):q.append(at)
  if q.is_empty():continue
  q.sort_custom(func(a,b):return absf(a.distance_to(p)-2.9)<absf(b.distance_to(p)-2.9))
  if views.any(func(v):return v[1].distance_to(p)<8.):continue
  views.append([q[0],p])
  if views.size()>=4:break
 check(not views.is_empty(),"Vistas de alcorques sin oclusión")
 for i in views.size():
  var eye:Vector3=views[i][0];var p:Vector3=views[i][1]
  g.pos=eye;g.pos.y=level.surface(eye.x,eye.z,0.)
  var d=p+Vector3.UP*.22-g.pos-Vector3.UP*1.5
  g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=g.pos.y+1.5;g.camera.fov=59.
  for j in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/mountains-alcorque-"+str(i)+".png")
  if i==0:
   # Foto auxiliar de material: desactivación temporal de la niebla rasante.
   var fx=g.get_node("Atmosfera")
   fx.niebla_rasante=false;fx.rasante.actualizar()
   for j in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/mountains-alcorque-inspeccion.png")
   fx.niebla_rasante=true;fx.rasante.actualizar()
 quit(errores)
