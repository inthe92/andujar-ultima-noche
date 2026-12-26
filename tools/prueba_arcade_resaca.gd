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
 var sim=g.sim;var d=sim.arcade;var r=d.resaca;var p=sim.players[1]
 check(p.owned==1 and not r.has_method("elegir_ofertas"),"Arcade nuevo sin XP ni cartas")
 var before=sim.tick
 for i in 30:d.baja(p,{"k":0,"p":p.p})
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
 sim.step({1:inp},1./60.)
 check(sim.tick>before and g.state=="play" and p.owned==1,"Muchas bajas no pausan ni regalan armas")
 sim.enemies.clear()
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<7. and q.distance_to(p.p)>1. and sim.level.visible(p.p+Vector3.UP*.65,q+Vector3.UP*.9))
 if vecinos.is_empty():check(false,"Punto visible para onda");quit(1);return
 sim.add_enemy(vecinos[0],0);var e=sim.enemies.back();e.life=15.
 var kills=p.kills;var cr=d.zonas.creditos
 r.pulso(sim,d,p,vecinos[0],3.,60.,Color.ORANGE)
 check(e.life<=0 and p.kills>kills and d.zonas.creditos>cr,"Onda de barril real concede bajas, puntos y créditos")
 check(r.efectos.size()>0,"Onda visible")
 for i in 100:r.fx(p.p,p.p,Color.ORANGE,2.)
 r.render(p)
 check(r.efectos.size()<=r.MAX_FX and r.rings.size()==r.MAX_FX,"Ondas acotadas sin poderes por nivel")
 r.actualizar(sim,d,p,.4);r.render(p)
 check(r.efectos.is_empty(),"Ondas desaparecen automáticamente")
 # Se mantiene el jefe de cada ola y no se atasca el último rehén.
 d.ronda=4;d.empezar(p);sim.enemies.clear()
 d.actualizar(sim,.1)
 check(not sim.enemies.any(func(e):return e.get("jefe_arcade",false)),"Quinta ola empieza con horda")
 if not sim.enemies.is_empty():sim.enemies[0].life=1000000.
 d.pendientes=1;d.siguiente=0.
 d.actualizar(sim,.1)
 check(d.jefe(sim)==null and d.pendientes==1,"Jefe espera al último enemigo normal")
 sim.enemies.clear();sim.add_enemy(vecinos[0],0)
 var rehen=sim.enemies.back();rehen.life=20.;rehen.arcade_held=true
 p.arcade_escudo=rehen.id;p.arcade_escudo_hp=38
 d.actualizar(sim,.1)
 check(p.arcade_escudo<0 and rehen.life<=0,"Último rehén resuelto")
 d.presentacion.limpiar() # aquí se prueba el combate, no su entrada
 var boss=d.jefe(sim)
 check(boss!=null and boss.get("elite_arcade",false) and d.pendientes==0 and d.vivos(sim)==1,"Quinta ola reserva al Nazareno del Fuego al final")
 if boss!=null:
  # El Nazareno es de contacto, no un lanzador genérico.
  check(boss.brutal=="nazareno_fuego" and boss.brutal_maza,"Jefe con comportamiento especializado")
  p.safe=999.;boss.delay=0.;boss.flash=0.;boss.p=p.p+Vector3.BACK*2.
  var released=false
  for i in 30:
   if d.demonios.preparar_maza(boss,p,.05)==2:released=true;break
  check(released,"El jefe ejecuta su ataque tras el aviso")
  sim.bolts.clear();d.demonios.golpe_maza(sim,d,boss,p)
  check(sim.bolts.is_empty() and not d.resaca.efectos.is_empty(),"El Nazareno usa un ataque de área")
  var anteriores=d.zonas.creditos
  r.dano(sim,d,p,boss,boss.life+1.);d.tras_tick(sim)
  check(d.superadas<5 and boss.life>0,"Un impacto no derrota al jefe")
  for fase in range(1,4):
   while boss.jefe_fase<fase:r.reducir_vida(boss,boss.jefe_vida)
   for i in (45 if fase<3 else 12):sim.monsters(.065)
  r.reducir_vida(boss,30.,true)
  if boss.life<=0:d.baja(p,boss)
  d.tras_tick(sim)
  check(d.superadas==5 and d.jefe_derrotado and d.zonas.creditos>=anteriores+d.PAGA_GRANDE,"Matar al jefe termina oleada y concede recompensa")
 g.prepare()
 check(g.sim.players[1].owned==1 and g.sim.arcade.resaca.efectos.is_empty(),"Reinicio vuelve a pistola inicial y sin efectos")
 g.queue_free();await process_frame
 print("ARCADE RESACA · ",errores," fallos");quit(errores)
