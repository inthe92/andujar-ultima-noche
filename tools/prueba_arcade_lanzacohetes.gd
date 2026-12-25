extends SceneTree
# Juego ficticio Arcade: verifica el nuevo pickup, munición y efecto visual.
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
 var gun=Arms.LANZACOHETES;var inicial=p.p
 check(gun==11 and Arms.ARCADE_ACTIVAS.size()==8 and Arms.ARCADE_ACTIVAS[6]==gun and Arms.DESBROZADORA in Arms.ARCADE_ACTIVAS,"Séptima arma; anteriores intactas")
 check(p.owned==1 and p.arcade_cargas.size()==12 and p.arcade_reserva.size()==12,"Comienza únicamente con pistola")
 var objetos=d.pickups.objetos.filter(func(q):return q.gun==gun)
 check(objetos.size()==1 and objetos[0].p.distance_to(inicial)>100. and d.puntos.has(objetos[0].p),"Pickup único y distante al final del mapa")
 check(not d.botin.reponer(p,2),"No recoge una caja sin el arma")
 d.superadas=9 # sellos rotos: ver prueba_arcade_sellos
 p.p=objetos[0].p;d.pickups.actualizar(sim,p,d.botin,.2);g.reflect()
 check(p.owned&(1<<gun) and objetos[0].t<0. and g.next_gun==gun and p.arcade_cargas[gun]==1 and p.arcade_reserva[gun]==1,"Recoge, equipa y recibe sólo 1+1")
 for k in Arms.ARCADE_ACTIVAS:d.pickups.ganar_arma(p,k)
 g.reflect()
 var ev=InputEventKey.new();ev.keycode=KEY_7;ev.pressed=true;g._input(ev)
 check(g.next_gun==gun,"Tecla 7 selecciona")
 g.touch=true
 var tap=InputEventScreenTouch.new()
 tap.index=3;tap.pressed=true;tap.position=g.pad_input.buttons.weapon.get_center()
 g._input(tap);tap.pressed=false;g._input(tap)
 check(g.next_gun==Arms.BALLESTA,"Ciclo táctil incluye ballesta después de lanzacohetes")
 tap.pressed=true;g._input(tap);tap.pressed=false;g._input(tap)
 check(g.next_gun==Arms.SIDEARM,"Ciclo vuelve a pistola después de la octava")
 for i in 6:
  tap.pressed=true;g._input(tap);tap.pressed=false;g._input(tap)
 check(g.next_gun==gun,"Ciclo toca ARMA hasta nueva arma")
 var cajas=d.pickups.objetos.filter(func(q):return q.gun<0 and q.k==2 and not q.has("secreto"))
 check(cajas.size()==2 and cajas.all(func(q):return q.espera==0.),"Dos cajas de cohetes únicas en la ciudad")
 for caja in cajas:
  p.p=caja.p;d.pickups.actualizar(sim,p,d.botin,.2)
 check(p.arcade_reserva[gun]==3 and not d.botin.reponer(p,2),"Cada caja da uno, límite tres")
 p.gun=gun;p.p=d.natal;p.cool=0.;p.stage_r=0.;p.arcade_caos=false
 var cerca=d.puntos.filter(func(q):return q.distance_to(p.p)>4. and q.distance_to(p.p)<14. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 check(not cerca.is_empty(),"Objetivo de prueba en espacio real visible")
 sim.enemies.clear();sim.add_enemy(cerca[0],0);var e=sim.enemies.back();e.life=100.
 var delta:Vector3=e.p-p.p
 p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
 var tiros=p.shots
 sim.shoot(p,front,right)
 check(d.cohetes.bolas.size()==1 and p.arcade_cargas[gun]==0 and p.shots==tiros+1 and e.life==100.,"Proyectil visual consume una unidad antes del impacto")
 for i in 90:d.cohetes.actualizar(sim,d,p,1./60.)
 check(d.cohetes.bolas.is_empty() and e.life<=0. and p.kills>=1 and not d.resaca.efectos.is_empty(),"Impacto en escena real utiliza pulso y contabiliza baja")
 # Colisión contra una fachada real del mapa, usando sólo la visibilidad
 # del motor. El efecto debe aparecer antes de cruzar el tramo bloqueado.
 sim.enemies.clear()
 d.resaca.efectos.clear()
 var ojo=p.p+Vector3.UP*1.48
 var muro=[]
 for i in 16:
  var dir=Vector3(sin(TAU*i/16.),0,-cos(TAU*i/16.))
  var q=ojo+dir*12.
  if not sim.level.visible(ojo,q):muro.append(q)
 check(not muro.is_empty(),"Tramo oculto por geometría de la ciudad")
 if not muro.is_empty():
  var destino:Vector3=muro[0]
  d.cohetes.lanzar(ojo,destino-ojo)
  for i in 90:d.cohetes.actualizar(sim,d,p,1./60.)
  check(d.cohetes.bolas.is_empty() and not d.resaca.efectos.is_empty() and d.resaca.efectos.back().a.distance_to(ojo)<destino.distance_to(ojo),"Colisión visual detiene efecto antes de atravesar muro")
 var reservas=p.arcade_reserva[gun]
 p.gun=gun;p.cool=0.;p.stage_r=0.;p.queued=false
 for i in 120:Arms.step(p,1./60.,gun,false,true)
 check(p.arcade_cargas[gun]==1 and p.arcade_reserva[gun]==reservas-1,"Recarga una unidad realmente")
 p.arcade_caos=true;p.cool=0.;p.stage_r=0.;sim.shoot(p,front,right)
 check(p.arcade_cargas[gun]==0,"Caos nunca crea cohetes gratis")
 d.cohetes.limpiar()
 for i in 40:d.cohetes.lanzar(p.p+Vector3.UP,front)
 d.cohetes.render()
 check(d.cohetes.bolas.size()==d.cohetes.MAX_COHETES and d.cohetes.lote.multimesh.instance_count==d.cohetes.MAX_COHETES,"Pool acotado: siete cohetes por tiro, tres tiros")
 check(g.entrar_iglesia_arcade() and d.cohetes.bolas.is_empty() and p.owned&(1<<gun),"Transición conserva equipo y borra proyectiles exteriores")
 check(d.pickups.objetos.filter(func(q):return q.k==2).size()==1,"Un suministro de cohetes en iglesia")
 g.prepare();check(g.sim.players[1].owned==1 and g.sim.arcade.cohetes.bolas.is_empty(),"Reinicio restaura pistola y pool vacío")
 g.queue_free();await process_frame
 print("ARCADE LANZACOHETES · ",errores," fallos");quit(errores)
