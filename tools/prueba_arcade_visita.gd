extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func caminar(g,adelante:bool,ticks:int):
 var key=KEY_W if adelante else KEY_S
 var m:Vector2=g.pad_input.centers.move
 if g.touch:
  var ev=InputEventScreenTouch.new();ev.index=31;ev.position=m;ev.pressed=true;g._input(ev)
  var drag=InputEventScreenDrag.new();drag.index=31;drag.position=m+Vector2(0,-150 if adelante else 150);g._input(drag)
 else:
  var ev=InputEventKey.new();ev.keycode=key;ev.pressed=true;Input.parse_input_event(ev)
  await process_frame
 var inicial=g.sim.visita_iglesia
 for i in ticks:
  g._physics_process(1./60.)
  if inicial!=g.sim.visita_iglesia:break
 if g.touch:
  var ev=InputEventScreenTouch.new();ev.index=31;ev.position=m;ev.pressed=false;g._input(ev)
 else:
  var ev=InputEventKey.new();ev.keycode=key;ev.pressed=false;Input.parse_input_event(ev)
  await process_frame
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.size=Vector2i(1280,590)
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var exterior=sim.level;var env=g.city.cam.environment
 var puerta=g.entrada_san_miguel()
 check(not exterior.blocked(puerta,.34) and exterior.visible(Vector3(-20,1,108),puerta+Vector3.UP),"Puerta exterior real y transitable")
 sim.add_enemy(Vector3(-20,0,110),0)
 var e=sim.enemies.back();e.life=61
 d.ronda=4;d.pendientes=10;d.siguiente=30.;d.puntuacion=321;d.zonas.creditos=123
 p.p=Vector3(-20,0,108);p.safe=20.;p.hp=83
 g.yaw=0.;g.pitch=0.
 await caminar(g,true,40)
 check(sim.visita_iglesia and g.iglesia_arcade!=null,"Entrada automática caminando desde la calle")
 if not sim.visita_iglesia:print("POS ",p.p," input ",Input.is_key_pressed(KEY_W)," state ",g.state);quit(1);return
 var l=sim.level
 var tiempo=sim.timer;var enemigos=sim.enemies.size();var salud=p.hp;var vida=e.life
 var reservas=p.arcade_reserva.duplicate();var pickups=d.pickups.objetos.duplicate(true);var antes=e.p
 var retorno=g.visita_arcade_retorno.p
 if DisplayServer.get_name()!="headless":
  g.reflect();g.update_view();g.hud.queue_redraw()
  for i in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-visita-san-miguel.png")
 check(l.escena.has_node("BancosLateralesArcade") and not l.escena.has_node("Visitante") and g.city.cam.current,"Interior verdadero, misma cámara, sin segundo viewport")
 await caminar(g,true,80)
 check(p.p.z<l.ENTRADA.z-3. and g.visita_arcade_salida_armada,"Camina dentro, salida se rearma únicamente tras explorar")
 check(sim.timer==tiempo and e.p==antes and e.life==vida and p.hp==salud and sim.enemies.size()==enemigos and d.ronda==4 and d.pendientes==10,"Combate y reloj congelados, enemigo vivo conservado")
 check(d.pickups.objetos==pickups and p.arcade_reserva==reservas and d.zonas.creditos==123 and d.puntuacion==321,"Sin duplicación de recursos, munición, créditos ni puntaje")
 await caminar(g,false,190)
 check(not sim.visita_iglesia and g.iglesia_arcade==null and sim.level==exterior and g.city.cam.environment==env,"Salida andando libera escena y restaura ciudad/ambiente")
 check(p.p.distance_to(retorno)<3.5 and not exterior.blocked(p.p),"Retorno exacto a puerta, sin atravesar muro")
 check(e in sim.enemies and e.life==vida and d.puntos.size()>1900,"Mismos enemigos y navegación exterior sin reinicios")
 p.p=puerta;g.actualizar_puerta_arcade()
 check(not sim.visita_iglesia,"Histéresis bloquea reentrada accidental")
 p.p=Vector3(-20,0,108.7);g.actualizar_puerta_arcade()
 p.p=puerta;g.actualizar_puerta_arcade()
 check(sim.visita_iglesia,"Se puede volver a entrar")
 # La última misa puede iniciarse al visitar durante el descanso de la 19.
 g.salir_visita_arcade()
 p.p=Vector3(-20,0,108.7);g.actualizar_puerta_arcade()
 sim.enemies.clear();d.ronda=19;d.superadas=19;d.pendientes=0;d.pausa=0.;d.jefe_derrotado=true
 p.p=puerta;g.actualizar_puerta_arcade()
 g._physics_process(1./60.)
 check(d.iglesia and not sim.visita_iglesia and d.ronda==20 and d.pendientes==d.tamano(20),"Ola 20 desde puerta: combate final, no visita")
 check(g.iglesia_arcade!=null and sim.level==g.iglesia_arcade,"Final comparte el mismo interior")
 g.prepare()
 check(not sim.visita_iglesia and not g.sim.visita_iglesia and g.iglesia_arcade==null and g.sim.level==exterior,"Reinicio limpia interior y conserva ciudad")
 print("ARCADE VISITA · ",errores," fallos · ", "táctil" if g.touch else "PC")
 quit(errores)
