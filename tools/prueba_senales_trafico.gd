extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var datos=level.senales_trafico
 check(datos.total>=15 and datos.stop>=1 and datos.ceda>=2 and datos.paso>=6 and datos.peatonal>=4 and datos.restriccion>=4,"Señales peatonales y viales")
 check(datos.total==level.posiciones_senales.size(),"Inventario completo")
 for row in level.posiciones_senales:
  var p:Vector3=row.p
  check(not level.aceras.en_carril(Vector2(p.x,p.z)),"Fuera de la calzada "+row.calle)
  check(not level.blocked(p,.13),"Sin obstáculos existentes "+row.calle)
  if row.tipo in ["stop","ceda","paso"]:check(row.calle in level.aceras.ASFALTO and p.y>=.10,"Circulación solamente en calzada")
  else:check(row.calle not in level.aceras.ASFALTO,"Zona peatonal sin señales de circulación")
  for cruce in level.aceras.cruces:
   var off=p-cruce.p
   check(absf(off.dot(cruce.u))>=1.88 or absf(off.dot(cruce.n))>=4.2,"Vado libre")
  print("SEÑAL ",row.tipo," ",row.calle," ",row.p," N ",row.normal)
 for tipo in ["stop","ceda","paso","peatonal","restriccion","metal"]:
  check(g.city.material.has("trafico_"+tipo),"Material "+tipo)
 print("TRÁFICO · ",datos," · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var vistos=[]
 for row in level.posiciones_senales:
  if row.tipo in vistos:continue
  var p:Vector3=row.p;var n:Vector3=row.normal
  var r=Vector3.UP.cross(n)
  var eye=Vector3.ZERO
  var found=false
  for s in [0.,1.1,-1.1,2.1,-2.1,3.,-3.]:
   var q=p+n*3.1+r*s;q.y=0.
   if not level.blocked(q,.23) and level.visible(q+Vector3.UP*1.6,p+Vector3.UP*2.15):
    eye=q;found=true;break
  if not found:continue
  vistos.append(row.tipo)
  g.pos=eye;g.pos.y=level.surface(eye.x,eye.z,0.)
  var d=p+Vector3.UP*1.55-g.pos-Vector3.UP*1.6
  g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=g.pos.y+1.6;g.camera.fov=58.
  for j in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/mountains-senal-"+row.tipo+".png")
 quit(errores)
