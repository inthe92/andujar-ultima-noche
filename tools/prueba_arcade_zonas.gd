extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var z=d.zonas;var p=sim.players[1]
 check(z.final_abierto() and z.creditos==0 and sim.level.district(p.p)=="PLAZA DE ESPAÑA" and not g.city.has_node("AccesosArcade"),"Plaza de España inicial, mapa abierto y sin objeto de barreras")
 check(sim.level.arcade_limite_perfil.is_empty() and is_inf(sim.level.arcade_limite_z),"Sin fronteras físicas ni perfil de bloqueo")
 check(d.puntos.size()>1850 and d.puntos.all(func(q):return not sim.level.arcade_bloqueado(q,.64)),"Toda la red navegable desde la primera ola")
 check(g.district.alcorques_urbanos.get("alcorques",0)>=30,"Se conserva el atrezzo de toda la ciudad")
 var score=d.puntuacion
 d.baja(p,{"k":0})
 check(z.creditos==100 and d.puntuacion>score and not z.comprar(d,p),"Créditos sólo estadística; no se pueden comprar puertas")
 var barrios=["OLLERÍAS","JUEGO PELOTAS","CALDEREROS","HOYO","VALENCIANA","TRUCO","PLAZA DE LA CONSTITUCIÓN","ARCO DE CORREOS","PLAZA DE ESPAÑA","JARDINES DE SAN MIGUEL"]
 for i in barrios.size():
  var candidatos=d.puntos.filter(func(q):return sim.level.district(q)==barrios[i])
  check(not candidatos.is_empty(),"Zona navegable: "+barrios[i])
  if candidatos.is_empty():continue
  var at:Vector3=candidatos[candidatos.size()/2]
  var ruta=sim.level.nodes.get_point_path(sim.level.nodes.get_closest_point(d.natal),sim.level.nodes.get_closest_point(at))
  check(not ruta.is_empty() and ruta[ruta.size()-1].distance_to(at)<.1,"Barrio %d conectado al punto inicial sin comprar nada"%(i+1))
  var grupo_ok=true
  # Cada barrio, cinco semillas reproducibles. Si falla, queda la semilla
  # exacta en el log en vez de un error aleatorio difícil de repetir.
  for semilla in [17,103,709,2026,5237]:
   d.rng.seed=semilla+int(i)*97
   sim.enemies.clear();sim.bolts.clear();p.p=at;d.ronda=1;d.superadas=0;d.pendientes=17;d.siguiente=0.;d.lote=3
   d.grupos.clear();d.actualizar(sim,.01)
   var ok=d.vivos(sim)==3 and sim.enemies.all(func(e):return e.p.distance_to(at)<=30.1 and not sim.level.blocked(e.p,.45) and e.awake)
   if not ok:print("Semilla ",semilla," barrio ",barrios[i],": ",sim.enemies.map(func(e):return e.p.distance_to(at)))
   grupo_ok=grupo_ok and ok
  check(grupo_ok,"Cinco oleadas reales cerca del jugador en %s"%sim.level.district(at))
 check(not z.cerca(p.p) and z.precio()==0 and not sim.finished,"Sin interacción de accesos ni victoria prematura")
 g.prepare()
 check(g.sim.arcade.zonas.final_abierto() and g.sim.arcade.zonas.creditos==0 and g.sim.arcade.puntos.size()>1850,"Reinicio mantiene abierta la ciudad")
 g.queue_free();await process_frame
 print("ARCADE ZONAS · ",errores," fallos");quit(errores)
