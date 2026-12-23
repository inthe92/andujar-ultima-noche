extends SceneTree
const Clan=preload("res://noche/cofradia.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 if dem.manifest.is_empty():
  check(false,"Falta la biblioteca libre obligatoria de ocho especies")
  print("ARCADE DEMONIOS · ",errores," fallos");g.queue_free();await process_frame;quit(errores);return
 if OS.get_cmdline_user_args().has("--freedoom"):
  check(dem.es_libre,"Freedoom forzado sin acceder a recursos locales")
 var num_frames=0
 for dato in dem.manifest.values():num_frames+=dato.files.size()
 var texturas=dem.cache.keys().filter(func(k):return k.begins_with(dem.raiz_recursos))
 check(dem.manifest.size()==8 and num_frames>=400 and texturas.size()==num_frames,"Ocho especies y todos los sprites precargados desde "+("Freedoom BSD" if dem.es_libre else "Brutal Doom local"))
 var vistos:Dictionary={}
 for ola in range(1,21):
  for i in 45:
   var alias=dem.elegir(ola,45-i,d.rng,ola%5==0 and i==0)
   if not alias.is_empty():vistos[alias]=true
 check(vistos.size()==8,"Todas las especies entran progresivamente en veinte olas")
 check(dem.elegir(20,45,d.rng,true)=="cyber","Titán élite final")
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<14. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP,q+Vector3.UP))
 for alias in dem.ESPECIES:
  sim.enemies.clear()
  var row=dem.ESPECIES[alias]
  sim.add_enemy(vecinos[0],row.k);var e=sim.enemies.back()
  dem.configurar(e,alias,15)
  e.arcade=true;e.aim=p.p+Vector3.UP*1.08;e.brutal_rumbo=(p.p-e.p).normalized()
  e.stride=.03
  var walk=dem.info_frame(e,p.p,0.)
  var angulo=dem.info_frame(e,e.p-(p.p-e.p),0.)
  e.release=.2;var attack=dem.info_frame(e,p.p,.2);e.release=0.
  var life=e.life;e.life=0;e.dead=.20
  var death=dem.info_frame(e,p.p,.9);e.life=life;e.dead=0.
  check(not walk.is_empty() and not angulo.is_empty() and not attack.is_empty() and not death.is_empty() and walk.frame!=attack.frame and walk.angulo!=angulo.angulo,"Andar, dos direcciones, ataque y muerte: "+alias)
  sim.bolts.clear();p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.
  if row.lanz:sim.enemy_attack(e,p,e.p.distance_to(p.p));check(sim.bolts.size()==1 and sim.bolts[0].kind==row.bolt,"Proyectil real: "+alias)
  else:sim.enemy_attack(e,p,1.2);check(p.hp<100,"Contacto real: "+alias)
  if alias=="caco":sim.move_enemy(e,Vector3.ZERO,.05);check(e.p.y>.4,"Cacodemon levita")
 check(d.MAX_VIVOS==36 and Clan.BOLT_CAP==16 and dem.cadaveres.size()==16,"Presupuestos acotados de enemigos, proyectiles y cadáveres")
 # Prueba de sprites reales en la plaza sin cambiar posiciones del mapa.
 if DisplayServer.get_name()!="headless":
  d.zonas.zona=4;d.zonas.aplicar(d);sim.enemies.clear();sim.bolts.clear();p.hp=100;p.armour=45;p.safe=99.
  var anchor=Vector3(-32,0,72)
  p.p=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(anchor)<a.distance_squared_to(anchor) else a,d.natal)
  var usados=[]
  var i=0
  for alias in dem.ESPECIES:
   var ancho=(float(i%4)-1.5)*2.65
   var ref=p.p+Vector3(ancho,0,8.+floori(float(i)/4.)*4.)
   var pts=d.puntos.filter(func(q):return q.distance_to(ref)<7. and q.distance_to(p.p)>5. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP) and not usados.any(func(ocupado):return ocupado.distance_squared_to(q)<4.))
   if pts.is_empty():i+=1;continue
   pts.sort_custom(func(a,v):return a.distance_squared_to(ref)<v.distance_squared_to(ref))
   var at:Vector3=pts[0];usados.append(at)
   sim.add_enemy(at,dem.ESPECIES[alias].k);var e=sim.enemies.back()
   dem.configurar(e,alias,15);e.arcade=true;e.brutal_rumbo=(p.p-e.p).normalized();e.p.y+=e.brutal_flota
   i+=1
  d.ronda=15;d.pendientes=30;d.zonas.creditos=12300
  g.arcade_hud.mostrar_fps=false
  g.reflect();g.yaw=PI;g.pitch=0.;g.update_view();g.hud.queue_redraw()
  for frame in 20:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-demonios-freedoom.png" if dem.es_libre else "/tmp/arcade-demonios-calle.png")
  check(sim.enemies.size()>=6,"Especies visibles en escena real")
 g.queue_free();await process_frame
 print("ARCADE DEMONIOS · ",errores," fallos");quit(errores)
