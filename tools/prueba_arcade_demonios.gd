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
 if dem.manifest.size()!=dem.ESPECIES.size():
  check(false,"Faltan sprites de demonios propios")
  print("ARCADE DEMONIOS · ",errores," fallos");g.queue_free();await process_frame;quit(errores);return
 check(dem.manifest.has("romero") and dem.manifest.has("romera") and dem.manifest.has("cofrade") and dem.manifest.has("caballo") and dem.manifest.has("paloma") and dem.manifest.has("cofrade_maza") and dem.raiz_recursos==dem.ROOT_PROPIO,"Los seis originales siguen en el elenco propio")
 var num_frames=0
 for dato in dem.manifest.values():num_frames+=dato.files.size()
 var cargadas_al_inicio=dem.cache.keys().filter(func(k):return k.begins_with(dem.raiz_recursos)).size()
 check(cargadas_al_inicio<num_frames and cargadas_al_inicio>=dem.manifest.romero.files.size(),"Precarga inicial acotada a primera oleada: %s/%s texturas"%[cargadas_al_inicio,num_frames])
 var antes=dem.siguiente_precarga
 var hechas=dem.precargar_paso(3,1)
 check(hechas<=1 and dem.siguiente_precarga>=antes,"Trabajo incremental acotado por frame")
 var t_carga=Time.get_ticks_usec()
 dem.precargar()
 print("ARCADE PRECARGA · completar auditoría ",(Time.get_ticks_usec()-t_carga)/1000.," ms")
 var texturas=dem.cache.keys().filter(func(k):return k.begins_with(dem.raiz_recursos))
 check(num_frames>=245 and texturas.size()==num_frames,"Todos los sprites propios precargados: "+str(num_frames))
 # Referencias relativas a las hojas originales de los seis enemigos:
 # paloma y caballo ya alcanzan la resolución nativa del recorte de marcha.
 var min_ref={"romero":200,"romera":205,"cofrade":205,"caballo":155,"paloma":140,"cofrade_maza":244}
 var bytes_rgba=0
 var bytes_leyenda={}
 for alias in dem.ESPECIES:
  var dato=dem.manifest[alias]
  var dimensiones=true
  for nombre in dato.files:
   var frame=dato.files[nombre]
   var t=dem.cache.get(dem.raiz_recursos+alias+"/"+nombre)
   dimensiones=dimensiones and t!=null and t.get_size()==Vector2(frame.w,frame.h)
   # Las leyendas se cargan por oleada y se sueltan después; se miden aparte.
   if dem.ESPECIES[alias].ola>=99:bytes_leyenda[alias]=bytes_leyenda.get(alias,0)+int(frame.w)*int(frame.h)*4
   else:bytes_rgba+=int(frame.w)*int(frame.h)*4
  check(dimensiones and dato.ref>=min_ref.get(alias,175),"Texturas HD importadas con dimensiones reales: "+alias)
 check(bytes_rgba<=66*1048576,"Presupuesto de imágenes RGBA del elenco ampliado: %.2f MiB"% (bytes_rgba/1048576.))
 check(bytes_leyenda.size()==15 and bytes_leyenda.keys().all(func(a):return bytes_leyenda[a]<=(14 if a=="fogonero" else 8)*1048576),"Cada jefe de leyenda y los de la cuesta caben en 8 MiB; el del final, con tres aspectos, en 14")
 var vistos:Dictionary={}
 for ola in range(1,21):
  for i in 45:
   var alias=dem.elegir(ola,45-i,d.rng,ola%5==0 and i==0)
   if not alias.is_empty():vistos[alias]=true
 check(vistos.size()==dem.ESPECIES.size()-bytes_leyenda.size() and vistos.has("cofrade_maza") and vistos.has("romero") and vistos.has("romera") and vistos.has("cofrade") and vistos.has("caballo") and vistos.has("paloma"),"Solo los demonios propios entran durante veinte olas")
 check(dem.elegir(15,45,d.rng,true)=="mayordomo_caos" and dem.elegir(20,45,d.rng,true)=="virgen_noche","Jefes élite propios del final")
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<14. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP,q+Vector3.UP))
 for alias in dem.ESPECIES:
  if alias=="cofrade_maza" or dem.ESPECIES[alias].get("especial",false):continue
  sim.enemies.clear()
  var row=dem.ESPECIES[alias]
  sim.add_enemy(vecinos[0],row.k);var e=sim.enemies.back()
  dem.configurar(e,alias,15)
  e.arcade=true;e.aim=p.p+Vector3.UP*1.08;e.brutal_rumbo=(p.p-e.p).normalized()
  e.stride=.03
  var walk=dem.info_frame(e,p.p,0.)
  var angulo=dem.info_frame(e,e.p-(p.p-e.p),0.)
  var datos:Dictionary=dem.manifest[alias]
  # Los Trepadores sólo tienen dos láminas: ocho vistas y las poses de trepar.
  var corta:bool=row.ola>=99
  if corta:check(datos.states.walk.all(func(frame):return datos.frames[frame].size()==8),"Marcha en 8 direcciones, con un solo dibujo por cada una: "+alias)
  else:check(datos.states.walk.size()==4 and datos.states.walk.all(func(frame):return datos.frames[frame].size()==8),"4 fotogramas de marcha × 8 direcciones: "+alias)
  if not corta:check(datos.states.attack.size()==5 and datos.states.pain.size()>=3 and datos.states.death.size()>=5,"Todas las fases reales de ataque, impacto y muerte: "+alias)
  e.charge=.4;var preparar=dem.info_frame(e,p.p,.1);e.charge=.1;var apuntar=dem.info_frame(e,p.p,.1);e.charge=0.
  e.release=.2;var attack=dem.info_frame(e,p.p,.2)
  e.release=.12;var retroceso=dem.info_frame(e,p.p,.2)
  e.release=.04;var recuperar=dem.info_frame(e,p.p,.2);e.release=0.
  check([preparar.frame,apuntar.frame,attack.frame,retroceso.frame,recuperar.frame]==datos.states.attack,"Fogonazo sincronizado con el release real: "+alias)
  e.flash=.12;var impacto=dem.info_frame(e,p.p,.2);e.flash=.04;var ultimo=dem.info_frame(e,p.p,.2);e.flash=0.
  if not corta:check(impacto.frame!=ultimo.frame,"El impacto progresa al recibir daño: "+alias)
  var life=e.life;e.life=0;e.dead=.20
  var death=dem.info_frame(e,p.p,.9);e.life=life;e.dead=0.
  check(not walk.is_empty() and not angulo.is_empty() and not attack.is_empty() and not death.is_empty() and walk.frame!=attack.frame and walk.angulo!=angulo.angulo,"Andar, dos direcciones, ataque y muerte: "+alias)
  sim.bolts.clear();p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.
  if row.lanz:sim.enemy_attack(e,p,e.p.distance_to(p.p));check(sim.bolts.size()==1 and sim.bolts[0].kind==row.bolt,"Proyectil real: "+alias)
  else:sim.enemy_attack(e,p,1.2);check(p.hp<100,"Contacto real: "+alias)
  if alias=="paloma":
   e.stride=0.;e.phase=0.;e.charge=0.;e.release=0.;e.flash=0.
   var ala1=dem.info_frame(e,p.p,0.);var ala2=dem.info_frame(e,p.p,.13)
   check(ala1.frame!=ala2.frame,"Aleteo aun cuando se detiene")
   sim.move_enemy(e,Vector3.ZERO,.05);var altura=e.p.y
   e.life=0;e.dead=1.05;sim.monsters(.18)
   check(e.p.y<altura,"Cae durante su muerte, antes de quedar en cenizas")
 check(d.MAX_VIVOS==36 and Clan.BOLT_CAP==16 and dem.cadaveres.size()==36 and dem.MAX_CENIZAS==8,"Presupuestos acotados de enemigos, proyectiles y cadáveres")
 # Prueba de sprites reales en la plaza sin cambiar posiciones del mapa.
 if DisplayServer.get_name()!="headless":
  d.zonas.zona=4;d.zonas.aplicar(d);sim.enemies.clear();sim.bolts.clear();p.hp=100;p.armour=45;p.safe=99.
  var anchor=Vector3(-32,0,72)
  p.p=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(anchor)<a.distance_squared_to(anchor) else a,d.natal)
  var usados=[]
  var i=0
  for alias in dem.ESPECIES:
   if alias=="cofrade_maza" or dem.ESPECIES[alias].ola>=99 or dem.ESPECIES[alias].get("especial",false):continue
   var ancho:float=[-5.0,-2.2,2.2,5.0,0.][i]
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
  root.get_texture().get_image().save_png("/tmp/arcade-demonios-propios.png")
  check(sim.enemies.size()==5,"Los cinco demonios propios visibles en escena real")
 g.queue_free();await process_frame
 print("ARCADE DEMONIOS · ",errores," fallos");quit(errores)
