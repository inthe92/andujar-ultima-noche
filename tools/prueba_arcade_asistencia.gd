extends SceneTree
const Ayuda=preload("res://noche/arcade/asistencia.gd")
const Clan=preload("res://noche/cofradia.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
class MundoPrueba:
 var libre=true
 func visible(_a,_b):return libre
func toque(g,pos:Vector2):
 for pressed in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.index=101;ev.position=pos;ev.pressed=pressed
  g._input(ev)
func run():
 root.size=Vector2i(1280,590)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var nivel=MundoPrueba.new()
 var prueba={"level":nivel,"enemies":[{"p":Vector3(0,0,-8),"k":0,"life":40.}]}
 var base={"p":Vector3.ZERO,"arcade_eye":1.48}
 var exacto=Vector2(0,atan2(Clan.display_height(0)*.58-1.48,8.))
 var desviado=exacto+Vector2(.05,.01)
 var corregido=Ayuda.ajustar(prueba,base,desviado,1./60.)
 check(corregido.distance_to(exacto)<desviado.distance_to(exacto) and corregido.distance_to(desviado)<.01,"Corrección pequeña, sin salto al blanco")
 nivel.libre=false
 check(Ayuda.ajustar(prueba,base,desviado,1./60.)==desviado,"No apunta a través de obstáculos")
 nivel.libre=true
 check(Ayuda.ajustar(prueba,base,Vector2(.2,0),1./60.)==Vector2(.2,0),"Fuera del cono no ayuda")
 prueba.enemies[0].p=Vector3(0,0,-30)
 check(Ayuda.ajustar(prueba,base,desviado,1./60.)==desviado,"Sin ayuda a enemigos lejanos")
 prueba.enemies[0].p=Vector3(0,0,-8);prueba.enemies[0].life=0.
 check(Ayuda.ajustar(prueba,base,desviado,1./60.)==desviado,"Ignora cadáveres")
 # Entrada real, dentro del juego y con un enemigo de la escena.
 p.safe=999.;d.pausa=500.;d.ronda=0
 var candidatos=d.puntos.filter(func(q):return q.distance_to(p.p)<12. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 if candidatos.is_empty():check(false,"Punto real visible");quit(1);return
 sim.add_enemy(candidatos[0],0);var e=sim.enemies.back()
 e.life=999.;e.delay=100.
 var delta:Vector3=e.p+Vector3.UP*Clan.display_height(e.k)*.58-(p.p+Vector3.UP*1.48)
 exacto=Vector2(atan2(delta.x,-delta.z),atan2(delta.y,Vector2(delta.x,delta.z).length()))
 desviado=exacto+Vector2(.05,0)
 var anterior=g.pad_input.ayuda_apuntado
 g.pad_input.ayuda_apuntado=true
 g.touch=true;g.yaw=desviado.x;g.pitch=desviado.y;g.pad_input.aim_id=5
 g._physics_process(1./60.)
 check(absf(angle_difference(g.yaw,exacto.x))<.05,"Toque de puntería activa ayuda real")
 g.pad_input.clear();g.yaw=desviado.x;g.pitch=desviado.y
 g._physics_process(1./60.)
 check(is_equal_approx(g.yaw,desviado.x),"Sin dedo activo no mueve cámara")
 g.stop("pause")
 toque(g,g.menu_arcade.rectangulo(g,2).get_center())
 var filas=g.menu_arcade.opciones(g)
 var idx=filas.map(func(f):return f.id).find("assist")
 check(idx>=0,"Ajuste accesible desde pausa")
 toque(g,g.menu_arcade.rectangulo(g,idx).get_center())
 check(not g.pad_input.ayuda_apuntado,"Ayuda desactivable con toque")
 toque(g,g.menu_arcade.rectangulo(g,filas.size()-1).get_center())
 toque(g,g.menu_arcade.rectangulo(g,0).get_center())
 g.yaw=desviado.x;g.pitch=desviado.y;g.pad_input.aim_id=6
 g._physics_process(1./60.)
 check(is_equal_approx(g.yaw,desviado.x),"Desactivada no altera el apuntado")
 g.pad_input.ayuda_apuntado=true;g.touch=false;g.yaw=desviado.x;g.pitch=desviado.y
 g._physics_process(1./60.)
 check(is_equal_approx(g.yaw,desviado.x),"PC sin asistencia")
 g.pad_input.ayuda_apuntado=anterior;g.pad_input.save()
 g.queue_free();await process_frame
 print("ARCADE ASISTENCIA · ",errores," fallos");quit(errores)
