extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var inicio=load("res://noche/portada/inicio.tscn").instantiate()
 check(inicio.text.is_empty(),"Pantalla de carga sin el antiguo título Mountains")
 inicio.free()
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false)
 await process_frame
 check(g.arcade_mode and g.state=="title" and g.story_view==null and g.portada==null,"Solo aviso inicial, sin introducción de historia")
 g.begin()
 g.muted=false
 var sim=g.sim
 var d=sim.arcade
 var p=sim.players[1]
 # Escenario controlado, enemigo real en la plaza junto al jugador.
 var q:Vector3=d.punto(sim,p)
 sim.add_enemy(q,0)
 var e=sim.enemies.back()
 e.p=p.p+Vector3(3.,0.,0.)
 g.pos=p.p
 var v=g.voces_arcade
 v.avanzar(g,.1);v.avanzar(g,.1)
 check(v.total_voces==1 and v.fuentes.size()==v.MAX_FUENTES,"Una voz real y presupuesto fijo")
 var active=v.fuentes.filter(func(f):return f.playing)
 check(not active.is_empty() and active[0].global_position.is_equal_approx(e.p+Vector3.UP*1.35),"Se origina en el zombi, no en la cámara")
 e.p+=Vector3(.4,0.,.2)
 v.avanzar(g,.016)
 check(active[0].global_position.is_equal_approx(e.p+Vector3.UP*1.35),"Sigue al zombi durante el gruñido")
 e.charge=.4
 v.avanzar(g,.016)
 check(v.total_ataques==1,"Vocalización de ataque")
 e.life=0
 v.avanzar(g,.016);v.avanzar(g,.016)
 check(v.total_muertes==1,"Muerte sonora una sola vez")
 g.stop("pause")
 v.avanzar(g,.016)
 check(v.fuentes.all(func(f):return not f.playing),"Sin voces durante pausa")
 # Música: si hay pistas en el checkout, probar reproducción, pausa y cambio.
 var m=g.musica_arcade
 if not m.canciones.is_empty():
  g.begin();m.avanzar(g,.016)
  check(m.actual==0 and m.players[m.canal].playing,"Metal entra al jugar")
  check(m.players[m.canal].volume_db>=-5. and m.entradas[0]>=3.,"Metal presente y comienzo en el riff")
  check(g.fx.all(func(f):return f.bus=="ArcadeFX") and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("ArcadeFX"))<=-8.,"Efectos separados para no tapar el metal")
  check(AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter,"Limitador arcade protege contra saturación")
  g.stop("pause");m.avanzar(g,.016)
  check(m.players[m.canal].stream_paused,"Metal en pausa conserva posición")
  g.begin();m.avanzar(g,.016)
  check(not m.players[m.canal].stream_paused,"Metal se reanuda")
  if m.canciones.size()>1:
   d.ronda=3;m.avanzar(g,.016)
   check(m.actual==1,"Alternancia por oleadas")
   for i in 70:m.avanzar(g,1./60)
   check(not m.players[1-m.canal].playing,"Fundido termina sin duplicar música")
  g.stop("dead");m.avanzar(g,.016)
  check(m.players.all(func(f):return not f.playing),"Música se detiene al morir")
 else:
  check(m.actual<0,"Fallback silencioso sin pistas")
 g.queue_free()
 print("ARCADE AUDIO · ",errores," fallos")
 await process_frame;quit(errores)
