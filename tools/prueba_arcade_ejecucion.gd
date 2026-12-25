extends SceneTree
# Remate: machete y patada, demonio despiezado, cámara que vuelve y mundo intacto.
const DT=1./60.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);current_scene=g
 g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin();g.automatic=false;g.state="play";g.touch=true
 var sim=g.sim;var d=sim.arcade;var p:Dictionary=sim.players[1];var x=g.ejecucion;var at:Vector3=p.p;var A=d.acciones
 check(is_instance_valid(x.malla) and x.malla.get_parent()!=null,"El despiece está montado")
 check(A.DURACION_REMATE<1. and A.CONTACTO_PATADA<.35,"Más corto que antes: %.2f s, golpe a %.2f s"%[A.DURACION_REMATE,A.CONTACTO_PATADA])
 var armas=[];var tipos=[]
 for caso in 4:
  var jefe=caso==3
  p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO;p.hp=60;p.arcade_kick=0.;p.arcade_kick_fx=0.;p.arcade_remate_fx=0.;p.arcade_berserk=0.;g.yaw=0.;g.pitch=0.;sim.enemies.clear();d.pausa=100.
  # A un lado, dentro del alcance: la vista tiene que girarse a buscarlo.
  sim.add_enemy(at+Vector3(.7,0,-1.2),0);var e=sim.enemies.back();d.demonios.configurar(e,["romero","cofrade","romera","romero"][caso],1);e.life=10.;e.delay=20.
  if jefe:e.jefe_arcade=true;e.jefe_nombre="QA";e.jefe_vida=900.;e.jefe_fase=3;e.jefe_stun=3.;e.jefe_stun_total=5.
  g.reflect();g.update_view();var cam:Transform3D=g.camera.global_transform;var fov:float=g.camera.fov
  A.patada(sim,d,p,Vector3.FORWARD);g.reflect();g.update_view()
  var tick:int=sim.tick;var seq:int=p.arcade_remate_seq;armas.append(p.arcade_remate_evento.get("arma",""));tipos.append(x.tipo)
  var t=0.;var mirada=0.;var pose="";var centro=0.
  while p.arcade_remate_fx>0. and t<2.:
   g._process(DT);t+=DT
   var hacia=(e.p+Vector3.UP*1.1-g.camera.global_position).normalized();var de_frente:float=-g.camera.global_basis.z.dot(hacia)
   if not x.golpeado:mirada=maxf(mirada,de_frente)
   elif pose=="":pose=g.vista_brutal.accion_visual(p).nombre
  var m=null
  for q in d.demonios.muertes:
   if q!=null and q.e.id==e.id:m=q
  check(mirada>.97 and pose in ["corta","impacto"],"La vista busca a la víctima y el golpe cae en su pose (%s)"%pose)
  check(t<1.12 and sim.tick==tick and p.hp==68,"Dura %.2f s con el mundo quieto y una sola cura"%t)
  if jefe:check(x.trozos.is_empty() and m!=null and not m.get("despiezado",false),"El jefe conserva su muerte dibujada")
  else:check(m!=null and m.get("despiezado",false) and x.trozos.size() in [2,12],"El demonio sale en %d trozos de su dibujo"%x.trozos.size())
  check(p.arcade_kick_fx<=0. and g.vista_brutal.accion_visual(p).is_empty(),"Al acabar vuelve el arma, sin otra patada")
  g.update_view();check(g.camera.global_transform.origin.distance_to(cam.origin)<.02 and g.camera.global_basis.is_equal_approx(cam.basis) and absf(g.camera.fov-fov)<.01,"La cámara vuelve a su sitio")
  for i in 200:x.avanzar(g,DT)
  check(x.trozos.is_empty() and not x.malla.visible and not x.activa() and p.arcade_remate_seq==seq,"Los trozos desaparecen solos")
 check(armas==["machete","patada","machete","machete"] and tipos==[x.PARTIDO,x.VOLADO,x.REVENTADO,x.JEFE],"Se alternan: partido, a volar, reventado y jefe")
 # Omitir y reiniciar.
 p.arcade_kick=0.;sim.enemies.clear();sim.add_enemy(at+Vector3(0,0,-1.4),0);var v=sim.enemies.back();d.demonios.configurar(v,"romero",1);v.life=10.
 A.patada(sim,d,p,Vector3.FORWARD);g.reflect();g.update_view();for i in 5:g._process(DT)
 g.remate_tercera.omitir(g);g.update_view();check(p.arcade_remate_fx==0. and not g.remate_congelado(),"Se puede saltar")
 for i in 30:x.avanzar(g,DT)
 check(x.golpeado,"Aun saltado, el demonio revienta")
 x.limpiar();check(x.trozos.is_empty() and not x.activa(),"Partida nueva sin restos")
 print("ARCADE EJECUCION · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
