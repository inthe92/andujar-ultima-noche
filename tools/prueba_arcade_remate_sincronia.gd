extends SceneTree
# Caída, sangre y golpe de un remate deben coincidir, con cámara externa y sin ella.
const Acciones=preload("res://noche/arcade/brutal_acciones.gd")
const Behavior=preload("res://noche/conducta.gd")
const DT=1./60.
func _initialize():run.call_deferred()
func run():
 var errores=0
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin();g.automatic=false;g.state="play"
 var s=g.sim;var d=s.arcade;var p=s.players[1];var dem=d.demonios
 var at=Vector3.INF;var q=Vector3.INF
 for row in g.district.bot_points:
  var v=row+Vector3.FORWARD*1.25
  v.y=g.district.surface(v.x,v.z,row.y)
  if g.district.blocked(row,.35) or g.district.blocked(v,.48) or not g.district.visible(row+Vector3.UP*1.48,v+Vector3.UP*.7):continue
  if g.remate_tercera.encuadre(g.district,row,v,row+Vector3.UP*1.48).is_empty():continue
  at=row;q=v;break
 if not at.is_finite():print("FALLO sin lugar para el remate");quit(2);return
 for caso in [["romero",false,false],["romero",true,false],["cofrade",false,true],["nazareno_fuego",true,false]]:
  var alias:String=caso[0]
  g.remate_tercera.cancelar(g);g.touch=caso[1];g.state="play";g.map=false
  p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO;p.hp=70;p.arcade_kick=0.;p.arcade_remate_fx=0.;p.arcade_kick_fx=0.
  g.yaw=0.;g.pitch=0.;s.enemies.clear();d.pendientes=5;d.siguiente=100.;d.pausa=100.
  s.add_enemy(q,dem.ESPECIES[alias].k)
  var e=s.enemies.back();dem.configurar(e,alias,1);e.life=14.;e.delay=20.;e.awake=true
  if caso[2]:e.jefe_arcade=true;e.jefe_nombre="QA";e.jefe_vida=1000.;e.jefe_fase=3;e.jefe_stun=3.;e.jefe_stun_total=5.
  g.reflect();g.update_view()
  var fx0:int=g.carnage.remates_fx
  d.acciones.patada(s,d,p,Vector3.FORWARD);g.reflect();g.update_view()
  var externa:bool=g.remate_tercera.activo()
  var m=null
  for row in dem.muertes:
   if row!=null and row.e.id==e.id:m=row
  var contacto=Acciones.CONTACTO_PUNO if externa else Acciones.CONTACTO_PATADA
  var espera="pain" if dem.manifest[alias].states.has("pain") else "death"
  var t=0.;var cae=-1.;var sangra=-1.;var toca=-1.;var quieta=true
  while p.arcade_remate_fx>0. and t<2.:
   g._process(DT);t+=DT
   if m.t>0. and cae<0.:cae=t
   if g.carnage.remates_fx>fx0 and sangra<0.:sangra=t
   var pose=g.remate_tercera.fotograma==2 if externa else str(g.vista_brutal.accion_visual(p).get("nombre","")) in ["impacto","corta"]
   if pose and toca<0.:toca=t
   if cae<0.:quieta=quieta and dem.ficha(m.e,g.camera.global_position,0.).frame in dem.manifest[alias].states[espera].slice(0,1)
  var ok=externa==(not caso[1] and not caso[2]) and quieta and [cae,sangra,toca].all(func(v):return absf(v-contacto)<=DT*2.01)
  print("OK " if ok else "FALLO ","%s · %s · cae %.2f s, sangra %.2f s, golpe %.2f s (previsto %.2f)"%[alias,"cámara externa" if externa else "primera persona",cae,sangra,toca,contacto])
  if not ok:errores+=1
  for i in 150:dem.avanzar_muertes(DT,g.camera.global_position,0.,s.level)
  var completa=m.terminada
  print("OK " if completa else "FALLO ",alias," termina su caída después de la toma")
  if not completa:errores+=1
 # Marcha: ninguna especie a pie pasa más de doce poses por segundo.
 for alias in dem.ESPECIES:
  var n=dem.manifest[alias].states.walk.size()
  if n<2 or alias in ["paloma","demonio_alada"]:continue
  var e={"brutal":alias,"life":50.,"flash":0.,"charge":0.,"release":0.,"stride":0.,"phase":0.,"id":1,"p":Vector3.ZERO,"brutal_altura":2.}
  var cambios=0;var antes="";var vistas={}
  for i in 120:
   Behavior.walk_cycle(e,dem.ESPECIES[alias].vel*DT)
   var pose=dem.ficha(e,Vector3(0,0,5),0.).frame
   cambios+=int(pose!=antes);antes=pose;vistas[pose]=true
  var bien=vistas.size()==n and cambios/2.<=12.
  print("OK " if bien else "FALLO ",alias," marcha con sus ",n," poses a ",cambios/2.," por segundo")
  if not bien:errores+=1
 print("ARCADE REMATE SINCRONIA · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
