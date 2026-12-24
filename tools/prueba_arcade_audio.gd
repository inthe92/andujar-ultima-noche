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
 var Demonios=preload("res://noche/arcade/demonios.gd")
 check(v.extras.size()==7 and v.extras.values().all(func(c):return c is AudioStreamOggVorbis and c.get_length()>0.),"Siete voces HQ CC0 cargadas y reproducibles")
 check(v.PERFILES.size()==Demonios.ESPECIES.size() and Demonios.ESPECIES.keys().all(func(a):return v.PERFILES.has(a)),"Cada uno de los 16 demonios tiene identidad de voz")
 var familias={}
 for alias in Demonios.ESPECIES:
  var ficha={"brutal":alias}
  familias[v.perfil(ficha)[0]]=true
  for fase in 3:check(v.clips_para(ficha,fase).size()>=2,"%s fase %d: alternativas reales"%[alias,fase])
 check(familias.size()==5,"Cinco familias diferenciadas de voces")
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
 v.reiniciar()
 # Horda simultánea: aun cuando entran doce cargas/muertes en el mismo
 # fotograma, el mezclador no dispara doce voces ni pierde su límite de 7.
 e.life=100.;e.charge=.4
 for i in 12:
  sim.add_enemy(q,0);var n=sim.enemies.back();n.p=p.p+Vector3(3.+float(i)*.1,0.,0.);n.charge=.4
 v.avanzar(g,.016)
 check(v.total_ataques==1 and v.fuentes.filter(func(f):return f.playing).size()<=7,"Horda simultánea: sólo un grito de ataque por intervalo")
 for n in sim.enemies:n.life=0.
 v.avanzar(g,.016)
 check(v.total_muertes==1 and v.fuentes.filter(func(f):return f.playing).size()<=7,"Muerte múltiple no satura voces")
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
  if m.canciones.size()==3:
   var canal=m.canal
   d.ronda=3;m.avanzar(g,.016)
   check(m.actual==0 and m.canal==canal,"Oleadas normales no reinician ni duplican música")
   d.ronda=5;m.avanzar(g,.016)
   check(m.actual==1 and m.mezcla<1.,"Tema distinto para oleada especial")
   for i in 70:m.avanzar(g,1./60)
   check(not m.players[1-m.canal].playing,"Fundido termina sin duplicar música")
   d.ronda=20;d.iglesia=true;m.avanzar(g,.016)
   check(m.actual==2 and m.mezcla<1.,"Tema de iglesia y fase final")
   for i in 70:m.avanzar(g,1./60)
   check(m.players.filter(func(f):return f.playing).size()==1,"Final conserva únicamente una pista activa")
  g.stop("dead");m.avanzar(g,.016)
  check(m.players.all(func(f):return not f.playing),"Música se detiene al morir")
 else:
  check(m.actual<0,"Fallback silencioso sin pistas")
 g.queue_free()
 print("ARCADE AUDIO · ",errores," fallos")
 await process_frame;quit(errores)
