extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var gun=Arms.BALLESTA
 var armas=d.pickups.objetos.filter(func(q):return q.gun==gun)
 check(armas.size()==1 and not d.botin.reponer(p,d.botin.CRANEOS),"Ballesta única y cráneos sólo para arma poseída")
 d.superadas=9 # sellos rotos: ver prueba_arcade_sellos
 p.p=armas[0].p;d.pickups.actualizar(sim,p,d.botin,.2);g.reflect()
 check(bool(p.owned&(1<<gun)) and p.arcade_cargas[gun]==1 and p.arcade_reserva[gun]==3 and g.next_gun==gun,"Recogida real de ballesta y equipo")
 check(g.vista_brutal.disponible(gun) and g.vista_brutal.grupos_propios.has("ballesta"),"Ballesta FPP de arte original")
 p.gun=gun;p.p=d.natal;p.cool=0.;p.stage_r=0;p.swap_time=0.;p.safe=999.
 var cerca=d.puntos.filter(func(q):return q.distance_to(p.p)>4. and q.distance_to(p.p)<14. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 check(not cerca.is_empty(),"Blanco visible")
 if not cerca.is_empty():
  sim.enemies.clear();sim.add_enemy(cerca[0],0);var e=sim.enemies.back();e.life=200.
  var delta:Vector3=e.p-p.p
  p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
  var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
  sim.shoot(p,front,right)
  check(e.life==55. and p.arcade_cargas[gun]==0,"Impacto potente de ballesta y consume cráneo")
  check(g.vista_brutal.fotograma(p,gun,0.)=="destello","Destello inmediato de la hoja nueva")
  p.cool=p.arcade_ciclo-.2
  check(g.vista_brutal.fotograma(p,gun,0.)=="recobra","El fogonazo desaparece pronto")
  p.cool=p.arcade_ciclo-.5
  check(g.vista_brutal.fotograma(p,gun,0.)=="reposo2","Cámara vacía después de disparar")
  sim.shoot(p,front,right)
  check(e.life==55.,"No permite segundo disparo hasta recargar")
  for i in 180:Arms.step(p,1./60.,gun,false,true)
  check(p.arcade_cargas[gun]==1 and p.arcade_reserva[gun]==2,"Recarga de un cráneo, reserva real")
  check(g.vista_brutal.fotograma(p,gun,0.)=="reposo","Cráneo visible solamente tras cargar")
  p.arcade_cargas[gun]=0;p.arcade_reserva[gun]=0
  check(g.vista_brutal.fotograma(p,gun,0.)=="reposo2","Sin munición el sprite queda vacío")
  p.stage_r=Arms.MAG;p.progress=.1
  check(g.vista_brutal.fotograma(p,gun,0.)=="tensa","Primera fase de recarga tensa cuerda")
  p.progress=.5
  check(g.vista_brutal.fotograma(p,gun,0.)=="inserta","Segunda fase representa insertar cráneo")
  p.progress=.65;p.arcade_cargas[gun]=1
  check(g.vista_brutal.fotograma(p,gun,0.)=="reposo","Recarga termina en cráneo encendido")
  p.stage_r=0;p.progress=0.;p.arcade_reserva[gun]=2
 var propiedad=p.owned
 var reserva=p.arcade_reserva.duplicate()
 d.acciones.otorgar(d,p,0)
 check(Arms.berserk_activo(p) and p.gun==Arms.SHAKER and p.arcade_arma_preberserk==gun and p.owned==propiedad,"Berserk temporal equipa puños sin alterar inventario")
 check(g.vista_brutal.disponible(Arms.SHAKER) and g.vista_brutal.grupos_propios.has("punos_berserk"),"Arte original de los puños")
 p.cool=0.;p.stage_r=0;p.swap_time=0.
 var vecino=[]
 for i in 12:
  var dir=Vector3.BACK.rotated(Vector3.UP,TAU*float(i)/12.)
  var q=sim.level.slide(p.p,dir*1.65)
  if q.distance_to(p.p)>1. and not sim.level.blocked(q,.42) and sim.level.visible(q+Vector3.UP,p.p+Vector3.UP):vecino.append(q)
 check(not vecino.is_empty(),"Objetivo de cuerpo a cuerpo alcanzable")
 if not vecino.is_empty():
  sim.enemies.clear();sim.add_enemy(vecino[0],0);var e=sim.enemies.back();e.life=70.
  var delta:Vector3=e.p-p.p
  p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.-1.48,Vector2(delta.x,delta.z).length()))
  sim.shoot(p,Vector3(sin(p.dir.x),0,-cos(p.dir.x)),Vector3(cos(p.dir.x),0,sin(p.dir.x)))
  check(e.life<=0. and p.arcade_reserva==reserva,"Puños golpean enemigo cercano sin gastar munición")
  p.shot=.25;p.cool=.25;p.arcade_ciclo=.42;p.shots=1
  var izq=g.vista_brutal.fotograma(p,Arms.SHAKER,0.)
  p.shots=2;var der=g.vista_brutal.fotograma(p,Arms.SHAKER,0.)
  check(izq!="" and der!="" and izq!=der,"Puños alternan animación izquierda y derecha")
 for i in 10:Arms.step(p,.05,Arms.SIDEARM,false,false)
 check(p.gun==Arms.SHAKER,"El arma que ya estaba pedida no interrumpe el modo Berserk")
 d.acciones.entrada(sim,d,p,{},15.1,true,Vector3.FORWARD,Vector3.RIGHT)
 check(not Arms.berserk_activo(p) and p.gun==gun and p.owned==propiedad and p.arcade_reserva==reserva,"Restituye el arma previa y la reserva al terminar")
 # Pedir otra arma distinta sí suelta los puños, y sólo si se tiene.
 d.acciones.otorgar(d,p,0)
 for i in 3:Arms.step(p,.05,gun,false,false)
 var falta=p.owned;p.owned&=~(1<<Arms.RIFLE)
 for i in 3:Arms.step(p,.05,Arms.RIFLE,false,false)
 check(Arms.berserk_activo(p) and p.gun==Arms.SHAKER,"Pedir un arma que no se tiene no quita el Berserk")
 p.owned=falta;Arms.step(p,.05,Arms.SIDEARM,false,false)
 check(not Arms.berserk_activo(p) and p.arcade_berserk==0. and p.gun==Arms.SIDEARM and p.arcade_arma_preberserk==-1,"Cambiar de arma suelta los puños y equipa la elegida")
 d.acciones.otorgar(d,p,0)
 for i in 3:Arms.step(p,.05,Arms.SIDEARM,false,false)
 check(Arms.berserk_activo(p) and p.gun==Arms.SHAKER,"El siguiente Berserk empieza de cero")
 g.queue_free();await process_frame
 print("ARCADE BERSERK BALLESTA · ",errores," fallos");quit(errores)
