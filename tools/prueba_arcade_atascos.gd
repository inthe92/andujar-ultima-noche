extends SceneTree
# Escena real, sin dependencias web. Reproduce el crecimiento de cadáveres
# y los rezagados al atravesar la ciudad durante varias oleadas.
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 # Antes, en 6047f04, 36 cadáveres terrestres seguían vivos en memoria
 # indefinidamente; incluso la paloma dejaba de contar al tocar suelo.
 for tanda in 10:
  for i in 36:
   sim.add_enemy(d.natal+Vector3(float(i%6)*.1,0,float(i/6)*.1),0)
   var e=sim.enemies.back()
   if i==0:d.demonios.configurar(e,"paloma",5);e.p.y=1.5
   d.resaca.dano(sim,d,p,e,e.life+1.)
  for i in 80:sim.monsters(1./60.)
  check(sim.enemies.is_empty(),"Tanda de 36 bajas %d: ninguna permanece en simulación"%(tanda+1))
  check(d.demonios.muertes.size()==d.demonios.MAX_CADAVERES,"Pool visual independiente y acotado")
 check(p.kills==360 and d.puntuacion>0,"360 bajas reales conservan puntuación")
 # Un jugador atraviesa la ciudad dejando un enemigo al otro extremo.
 var barrios=["OLLERÍAS","JUEGO PELOTAS","CALDEREROS","HOYO","VALENCIANA","TRUCO","PLAZA DE LA CONSTITUCIÓN","ARCO DE CORREOS","PLAZA DE ESPAÑA","JARDINES DE SAN MIGUEL"]
 var sitios:Array[Vector3]=[]
 for barrio in barrios:
  var qs=d.puntos.filter(func(q):return sim.level.district(q)==barrio)
  if not qs.is_empty():sitios.append(qs[qs.size()/2])
 check(sitios.size()==10,"Diez barrios navegables")
 var caminos=0
 for seed_ in [23,731,20261223]:
  g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1];p.safe=99999.
  d.rng.seed=seed_;sim.rng.seed=seed_
  d.ronda=13;d.empezar(p) # con gente de sobra para los diez barrios, sin llegar al jefe
  for i in sitios.size():
   p.p=sitios[i];p.dir=Vector2(PI if i%2==0 else 0.,0.)
   d.siguiente=0.
   # Enemigos reales persiguen a la nueva posición; limpiamos grupos por
   # daño simulado para no depender de precisión de un bot.
   for n in 180:sim.step({},1./60.)
   check(d.vivos(sim)<=d.MAX_VIVOS and d.pendientes>=0,"Semilla %d barrio %d: cap y deuda válidos"%[seed_,i+1])
   for e in sim.enemies.duplicate():
    if e.life>0:d.resaca.dano(sim,d,p,e,e.life+1.)
   for n in 90:sim.monsters(1./60.)
   if sim.enemies.is_empty():caminos+=1
 check(caminos==30,"30 cambios de barrio sin acumular cadáveres")
 # Prueba dirigida del bloqueo típico: vivos lejos, ningún enemigo visible
 # cerca y sin nuevas apariciones cuando la reserva del jefe es lo único.
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 p.p=sitios[8];p.dir=Vector2(PI,0.);p.safe=9999.
 d.ronda=8;d.pendientes=1;d.pausa=0.;d.siguiente=0.;d.jefe_derrotado=false
 var antiguo=sitios[0];sim.add_enemy(antiguo,0)
 var rezagado=sim.enemies.back();rezagado.arcade=true
 var id=rezagado.id;var vida=rezagado.life;var score=d.puntuacion;var bajas=p.kills
 for i in 15:d.vigilar_rezagados(sim,p,1.)
 check(d.recuperados==1 and d.vivos(sim)==1 and rezagado.id==id and rezagado.life==vida and d.puntuacion==score and p.kills==bajas,"Recupera rezagado sin regalar baja, cambios de identidad ni avance")
 check(rezagado.p.distance_to(p.p)<30. and not sim.level.blocked(rezagado.p,.54),"Reubicación a nodo libre cercano, fuera de contacto inmediato")
 d.resaca.dano(sim,d,p,rezagado,vida+1.)
 for i in 80:sim.monsters(1./60.)
 d.actualizar(sim,.8)
 check(d.jefe(sim)!=null and d.pendientes==0 and d.vivos(sim)==1,"Tras último rezagado aparece jefe real")
 d.presentacion.limpiar() # aquí se prueba el combate, no su entrada
 var jefe=d.jefe(sim)
 d.resaca.dano(sim,d,p,jefe,jefe.life+1.);d.tras_tick(sim)
 check(d.superadas<8 and jefe.life>0,"El jefe resistente no concede la oleada al primer golpe")
 for fase in range(1,4):
  while jefe.jefe_fase<fase:d.resaca.reducir_vida(jefe,jefe.jefe_vida)
  if fase<3:
   for i in 45:sim.monsters(.065)
  else:
   for i in 12:sim.monsters(.065)
 d.resaca.reducir_vida(jefe,30.,true)
 if jefe.life<=0:d.baja(p,jefe)
 d.tras_tick(sim)
 check(d.superadas==8 and d.jefe_derrotado,"La ola sólo se supera tras abatir jefe")
 # Escudo huérfano reproduce enemigo invisible/intocable; válido no se toca.
 sim.enemies.clear();sim.add_enemy(p.p+Vector3(2,0,0),0)
 var h=sim.enemies.back();h.arcade_held=true;p.arcade_escudo=-1
 d.vigilar_rezagados(sim,p,1.)
 check(not h.arcade_held and h.life>0,"Escudo huérfano recupera actor sin matarlo")
 h.arcade_held=true;p.arcade_escudo=h.id;d.vigilar_rezagados(sim,p,1.)
 check(h.arcade_held,"Escudo activo del jugador permanece intacto")
 # Caso imposible pero seguro: contador cero sin jefe abatido.
 sim.enemies.clear();p.arcade_escudo=-1;d.ronda=9;d.superadas=8;d.pendientes=0;d.pausa=0.;d.jefe_derrotado=false
 score=d.puntuacion
 d.actualizar(sim,.01)
 check(d.pendientes==1 and d.superadas==8 and d.puntuacion==score,"Reserva de jefe perdida se reconstruye sin victoria ficticia")
 d.actualizar(sim,.6)
 check(d.jefe(sim)!=null and d.vivos(sim)==1 and d.pendientes==0,"Jefe recuperado sale normalmente")
 g.queue_free();await process_frame
 print("ARCADE ATASCOS · ",errores," fallos");quit(errores)
