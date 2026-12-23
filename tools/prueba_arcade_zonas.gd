extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var sim=g.sim;var d=sim.arcade;var z=d.zonas;var p=sim.players[1]
 check(z.zona==0 and z.creditos==0 and p.p.z<-58. and g.city.has_node("AccesosArcade"),"Ollerías inicial, sin créditos ni accesos comprados")
 check(g.district.alcorques_urbanos.get("alcorques",0)>=30,"Se conserva el atrezzo de toda la ciudad")
 var score=d.puntuacion
 d.baja(p,{"k":0})
 check(z.creditos==100 and d.puntuacion>score,"Créditos por baja separados de puntos")
 check(not z.comprar(d,p),"No se compra desde lejos")
 var total=d.puntos.size()
 for i in 4:
  var corte:float=z.CORTES[i]
  var precio:int=z.precio()
  var cercanos=d.puntos.filter(func(q):return z.cerca(q) and not sim.level.blocked(q,.54))
  check(not cercanos.is_empty() and not z.tramos.is_empty(),"Acceso %d visible y alcanzable desde la zona abierta"%(i+1))
  if cercanos.is_empty():break
  p.p=cercanos[0]
  check(sim.level.blocked(Vector3(p.p.x,0,corte+.1)) and sim.level.blocked(Vector3(p.p.x,9.,corte+.1)),"Límite %d impide pasar incluso saltando"%(i+1))
  var id=sim.level.nodes.get_closest_point(Vector3(p.p.x,0,corte+12.),true)
  check(sim.level.nodes.is_point_disabled(id) or sim.level.nodes.get_point_position(id).z<corte,"Navegación cerrada en zona %d"%(i+2))
  z.creditos=precio+17
  d.superadas=z.requisito()-1
  check(not z.comprar(d,p),"No abre antes de superar la oleada requerida")
  d.superadas=z.requisito()
  z.creditos=precio-1
  check(not z.comprar(d,p) and z.creditos==precio-1 and z.zona==i,"Rechaza compra sin fondos")
  if DisplayServer.get_name()!="headless" and i==0:
   g.reflect();g.pos=p.p-Vector3.BACK*2.;g.yaw=PI;g.pitch=0.;g.update_view();g.hud.queue_redraw()
   for frame in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/arcade-acceso-ollerias.png")
  z.creditos=precio+17
  # Entrada exactamente como la usa el jugador.
  var ev=InputEventKey.new();ev.keycode=KEY_E;ev.pressed=true
  g._input(ev)
  check(z.zona==i+1 and z.creditos==17 and d.puntos.size()>total,"Compra abre zona, descuenta precio y amplía navegación")
  total=d.puntos.size()
  check(not sim.level.blocked(Vector3(p.p.x,9.,corte+.1)) or sim.level.inside(Vector2(p.p.x,corte+.1))==false,"Frontera anterior ya no bloquea la altura")
  check(d.puntos.all(func(q):return q.z+.64<=sim.level.arcade_limite_z),"Apariciones solo en zonas desbloqueadas")
  if DisplayServer.get_name()!="headless" and i==0:
   g.pos=p.p;g.yaw=PI;g.pitch=0.;g.reflect();g.update_view();g.hud.queue_redraw()
   for frame in 8:await RenderingServer.frame_post_draw
 check(z.final_abierto() and z.tramos.is_empty() and z.vista.get_child_count()==0 and d.puntos.any(func(q):return q.z>110. and q.x<-20.),"Ayuntamiento final y todas las calles abiertas")
 check(not sim.finished,"Supervivencia sin límite tras el Ayuntamiento")
 g.prepare()
 check(g.sim.arcade.zonas.zona==0 and g.sim.arcade.zonas.creditos==0 and g.sim.players[1].p.z<-58.,"Reinicio devuelve créditos a cero y cierra todas las zonas")
 g.queue_free();await process_frame
 print("ARCADE ZONAS · ",errores," fallos")
 quit(errores)
