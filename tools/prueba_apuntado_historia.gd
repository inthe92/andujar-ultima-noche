extends SceneTree
const A=preload("res://noche/armas.gd")
const Match=preload("res://noche/partida.gd")
const Walk=preload("res://noche/marcha.gd")
const DT=1./60.
var fallos:=0
func _initialize():run.call_deferred()
func check(ok:bool,label:String):
 print("OK " if ok else "FALLO ",label)
 if not ok:fallos+=1
func muestreo(sim,p,n:int,giro:float=0.)->float:
 var pico:=0.
 for i in n:
  sim.actualizar_apuntado_historia(p,DT,true,giro)
  pico=maxf(pico,sim.desvio_apuntado.length())
 return pico
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false)
 g.begin();g.muted=true
 var sim=g.sim
 var p=sim.players[1]
 p.owned=3;p.mag=7;p.balas=12;p.gun=A.SIDEARM
 g.arsenal=3;g.next_gun=A.SIDEARM
 p.p=g.district.place([538,606]);g.yaw=2.38;g.pitch=-.08;p.dir=Vector2(g.yaw,g.pitch)
 g.reflect();g.update_view()
 p.v=Vector3.ZERO;p.hurt=0.;p.hp=100
 muestreo(sim,p,180)
 var reposo=muestreo(sim,p,240)
 p.v=Vector3.FORWARD*Walk.FORWARD
 muestreo(sim,p,40)
 var marcha=muestreo(sim,p,240)
 p.v=Vector3.FORWARD*Walk.RUN
 muestreo(sim,p,40)
 var carrera=muestreo(sim,p,240)
 check(reposo>.004 and reposo<.015,"Oscilación leve al estar quieto")
 check(marcha>reposo*2.5 and carrera>marcha*1.25,"Movimiento y carrera aumentan la inestabilidad")
 p.v=Vector3.ZERO
 muestreo(sim,p,40)
 check(sim.inquietud_apuntado>.35,"No recupera precisión instantáneamente")
 muestreo(sim,p,150)
 check(sim.inquietud_apuntado<.01,"Recuperación progresiva al detenerse")
 sim.energia_sprint=.1
 muestreo(sim,p,90)
 check(sim.inquietud_apuntado>.4,"El cansancio afecta a la estabilidad")
 sim.energia_sprint=1.
 muestreo(sim,p,150)
 muestreo(sim,p,45,2.4)
 check(sim.inquietud_apuntado>.5,"Giro brusco afecta al apuntado")
 var arcade=Match.new()
 check(arcade.direccion_apuntado_historia(Vector2(.4,.1),A.SIDEARM)==Vector2(.4,.1),"Arcade no cambia")
 check(not g.mostrar_reticula(),"Historia sin cruceta ni marcador de impacto")
 g.sim=arcade
 check(g.mostrar_reticula(),"Arcade conserva la cruceta")
 g.sim=sim
 p.gun=A.BRUSH;sim.actualizar_apuntado_historia(p,DT,true,0.)
 check(sim.desvio_apuntado.is_zero_approx(),"Herramientas no reciben deriva")
 p.gun=A.SIDEARM;g.gun=A.SIDEARM
 sim.desvio_apuntado=Vector2(.055,-.032)
 sim.retroceso_historia=.024
 var base=Vector2(g.yaw,g.pitch)
 var dir=sim.direccion_apuntado_historia(base,A.SIDEARM)
 g.update_view();await process_frame
 var centro=g.centro_reticula_historia()
 var pantalla=g.camera.get_viewport().get_visible_rect().size
 if g.hud.size.x>0. and g.hud.size.y>0.:
  var ray=g.camera.project_ray_normal(centro*pantalla/g.hud.size)
  var esperado=Vector3(sin(dir.x)*cos(dir.y),sin(dir.y),-cos(dir.x)*cos(dir.y))
  check(ray.dot(esperado)>.99998,"Proyección de comprobación coincide con eje ficticio efectivo")
  check(centro.distance_to(g.hud.size*.5)>3.,"Proyección de comprobación refleja la desviación")
 if DisplayServer.get_name()!="headless":
  for i in 4:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/mountains-sin-mira.png")
  g.touch=true;root.size=Vector2i(486,864);g.fit_window();g.update_view();await process_frame
  var punto=g.centro_reticula_historia()
  check(punto.distance_to(g.hud.size*.5)>3.,"Proyección de comprobación válida en vertical")
  for i in 4:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/mountains-sin-mira-vertical.png")
 print("APUNTADO HISTORIA · ",fallos," fallos · reposo ",reposo," marcha ",marcha," carrera ",carrera)
 g.queue_free();await process_frame;quit(fallos)
