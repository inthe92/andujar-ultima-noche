extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func toque(g,pos:Vector2):
 for pressed in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.index=101;ev.position=pos;ev.pressed=pressed
  g._input(ev)
func run():
 root.size=Vector2i(1280,590)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 # Estado de llegada desde las primeras 19 olas (probadas en arsenal).
 d.ronda=19;d.superadas=19;d.pausa=0.;d.jefe_derrotado=true
 d.zonas.creditos=50000;d.puntuacion=43210
 p.owned=1023;p.gun=4;p.rifle=21;p.reserve=90
 d.resaca.nivel=18;d.resaca.xp=12;d.resaca.rangos[0]=4
 g.next_gun=4
 g._physics_process(1./60.)
 check(d.ronda==19 and not d.iglesia and not sim.finished and d.puntuacion==43210,"La última ola espera la ruta, no regala créditos ni victoria")
 # Aperturas por el mismo input que usa escritorio/móvil.
 for i in 4:
  var accesos=d.puntos.filter(func(q):return d.zonas.cerca(q))
  if accesos.is_empty():check(false,"Acceso alcanzable");quit(1);return
  p.p=accesos[0]
  if g.touch:toque(g,g.pad_input.buttons.interact.get_center())
  else:
   var ev=InputEventKey.new();ev.keycode=KEY_E;ev.pressed=true
   g._input(ev)
 check(d.zonas.final_abierto(),"Apertura real de los cuatro accesos")
 var saldo=d.zonas.creditos
 g._physics_process(1./60.)
 check(not d.iglesia and d.ronda==19,"No teletransporta antes de llegar al Ayuntamiento")
 p.p=sim.level.nodes.get_point_position(sim.level.nodes.get_closest_point(Vector3(-33,0,105)))
 g._physics_process(1./60.)
 check(d.iglesia and d.ronda==20 and d.pendientes==90 and not sim.finished,"Ola 20 comienza sólo dentro de San Miguel")
 if not d.iglesia:quit(1);return
 var l=sim.level
 check(g.iglesia_arcade==l and l.escena.has_node("BancosDeLaNave") and not l.escena.has_node("Visitante") and g.city.cam.current,"Escena real de San Miguel, cámara y controles de Arcade")
 check(d.zonas.creditos==saldo and d.puntuacion==43210 and p.owned==1023 and p.reserve==90 and p.rifle==21 and d.resaca.nivel==18 and d.resaca.rangos[0]==4,"Equipo, reserva, crédito, puntuación y rangos intactos")
 check(l.dentro(p.p,.34) and l.blocked(l.ORIGEN+Vector3(-4.95,0,4.52)) and l.blocked(l.ORIGEN+Vector3(2.79,0,4.65)) and not l.blocked(l.ORIGEN+Vector3(0,0,2.)), "Suelo, bancos y pilares físicos, pasillo libre")
 check(d.puntos.size()>300 and d.puntos.all(func(q):return l.dentro(q,.54) and not l.blocked(q,.54)),"Navegación conectada a toda la nave, sin spawns externos")
 check(not l.visible(l.ORIGEN+Vector3(-4.95,1.3,1),l.ORIGEN+Vector3(-4.95,1.3,8)),"Pilar oculta línea de visión")
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":4,"reload":false}
 for i in 360:
  p.safe=20.
  sim.step({1:inp},1./60.)
 check(d.vivos(sim)>0 and sim.enemies.all(func(e):return l.dentro(e.p) and not l.blocked(e.p,.12)), "Horda real: seis segundos de simulación, apariciones y movimiento dentro")
 check(not sim.finished and d.restantes(sim)>1,"Sin victoria mientras quedan enemigos")
 # La horda anterior es aleatoria; medir el impacto sobre un blanco
 # conocido en el pasillo evita comparar contra una paloma que cambie de
 # altura o un enemigo que quede detrás de un banco en el mismo tick.
 sim.enemies.clear()
 p.p=l.ENTRADA;p.v=Vector3.ZERO;p.vy=0.;p.gun=4;p.cool=0.;p.stage_r=0;p.swap_time=0.
 sim.add_enemy(l.ORIGEN+Vector3(0,0,6.),0)
 var target=sim.enemies.back()
 target.life=100
 var delta=target.p-p.p
 var prev=target.life
 inp.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
 inp.fire=true
 for i in 9:sim.step({1:inp},1./60.)
 check(target.life<prev and p.shots>0,"Disparo real de la misma arma en San Miguel")
 sim.enemies.clear();sim.add_enemy(l.ORIGEN+Vector3(0,0,6.),0);target=sim.enemies.back()
 target.life=1
 target.brutal="romero";d.demonios.configurar(target,"romero",20);target.life=1
 p.p=l.ENTRADA
 p.dir=Vector2(0,atan2(1.1-1.48,p.p.distance_to(target.p)))
 p.cool=0.;p.stage_r=0
 sim.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
 check(target.life<=0 and target.get("arcade_muerte_registrada",false),"Baja real registra la animación en el pool intacto")
 for i in 20:d.demonios.avanzar_muertes(.10,p.p,float(i)*.1,l)
 check(d.demonios.muertes.any(func(m):return m!=null and m.terminada),"La muerte llega a cenizas en el nuevo nivel")
 g.reflect();g.update_view();g.hud.queue_redraw()
 if DisplayServer.get_name()!="headless":
  for i in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-iglesia-final.png")
 # Cierre acelerado: no fingimos que esto mide habilidad humana.
 for i in 400:
  if d.resaca.pendiente():d.resaca.elegir(0,p,d)
  d.actualizar(sim,.25)
  for e in sim.enemies:
   if e.life>0:
    if e.get("jefe_arcade",false):
     check(d.pendientes==0 and d.vivos(sim)==1 and e.jefe_nombre=="SEÑORA DE LAS BRASAS" and e.brutal_altura>=3.0,"Jefe final propio, después de la horda")
    p.kills+=1;d.baja(p,e)
  sim.enemies.clear();d.tras_tick(sim)
  if sim.finished:break
 check(sim.finished and d.victoria and d.superadas==20,"Sólo gana después de la última oleada dentro")
 g.reflect()
 check(g.state=="won","Pantalla existente de fin de Arcade")
 if g.touch:toque(g,g.pad_input.rect_fin(0).get_center())
 else:
  var seguir=InputEventKey.new();seguir.keycode=KEY_E;seguir.pressed=true
  g._input(seguir)
 for i in 60:
  if d.resaca.pendiente():d.resaca.elegir(0,p,d)
  d.actualizar(sim,.25)
  if d.ronda>20:break
 check(g.state=="play" and d.ronda==21 and d.iglesia and not sim.finished and sim.level==l,"Modo infinito continúa en la misma iglesia")
 g.prepare()
 check(not is_instance_valid(l.escena) and g.iglesia_arcade==null and not g.sim.arcade.iglesia and g.sim.arcade.zonas.zona==0,"Nueva partida vuelve a Ollerías, sin iglesia residual")
 g.queue_free();await process_frame
 print("ARCADE IGLESIA · ",errores," fallos");quit(errores)
