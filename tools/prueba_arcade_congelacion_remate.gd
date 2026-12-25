extends SceneTree
func _initialize():run.call_deferred()
func run():
 var errores=0
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin();g.automatic=false;g.state="play"
 var s=g.sim;var d=s.arcade;var p=s.players[1]
 var at=Vector3.INF;var q=Vector3.INF
 for row in g.district.bot_points:
  var v=row+Vector3.FORWARD*1.25
  v.y=g.district.surface(v.x,v.z,row.y)
  if g.district.blocked(row,.35) or g.district.blocked(v,.48):continue
  if not g.district.visible(row+Vector3.UP*1.48,v+Vector3.UP*.7):continue
  if g.remate_tercera.encuadre(g.district,row,v,row+Vector3.UP*1.48).is_empty():continue
  at=row;q=v;break
 if not at.is_finite():print("No valid location");quit(2);return
 for caso in ["desktop_normal","mobile_normal","desktop_boss"]:
  g.remate_tercera.cancelar(g);g.touch=caso=="mobile_normal";g.state="play";g.map=false
  p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO;p.hp=70;p.arcade_kick=0.;p.arcade_remate_fx=0.;p.arcade_kick_fx=0.
  g.yaw=0.;g.pitch=0.;s.enemies.clear();d.pendientes=5;d.siguiente=100.;d.pausa=100.
  s.add_enemy(q,d.demonios.ESPECIES.romero.k)
  var e=s.enemies.back();d.demonios.configurar(e,"romero",1);e.life=14.;e.delay=20.;e.awake=true
  if caso=="desktop_boss":
   e.jefe_arcade=true;e.jefe_nombre="QA";e.jefe_vida=1000.;e.jefe_fase=3;e.jefe_stun=3.;e.jefe_stun_total=5.
  g.reflect();g.update_view();d.acciones.patada(s,d,p,Vector3.FORWARD);g.reflect();g.update_view()
  var tick0=s.tick;var timer0=s.timer;var fx0=p.arcade_remate_fx;var cinematica=g.remate_tercera.activo()
  for i in 12:g._physics_process(1./60.)
  var congelado=e.life<=0. and fx0>0. and s.tick==tick0 and s.timer==timer0 and cinematica==(caso=="desktop_normal")
  print("OK " if congelado else "FALLO ",caso," congelado: ",s.tick-tick0," ticks; ",s.timer-timer0," s")
  if not congelado:errores+=1
  for i in 16:g._process(.10)
  var anterior=s.tick;g._physics_process(1./60.)
  var reanuda=p.arcade_remate_fx<=0. and s.tick>anterior and not g.remate_tercera_activo()
  print("OK " if reanuda else "FALLO ",caso," reanuda tras secuencia")
  if not reanuda:errores+=1
 print("ARCADE CONGELACION REMATE · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
