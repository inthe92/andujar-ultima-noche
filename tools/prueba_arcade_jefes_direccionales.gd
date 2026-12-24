extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 check(dem.manifest.size()==dem.ESPECIES.size(),"Todas las hojas propias válidas")
 var invalida=dem.manifest.romero.duplicate(true)
 invalida.frames[invalida.states.walk[0]].erase("8")
 check(not dem.hoja_direccional(invalida),"Rechaza hoja sin una dirección")
 var vistos={};var sin_hoja=0
 for ola in range(1,21):
  for i in 47:
   var a=dem.elegir(ola,47-i,d.rng,false)
   if not dem.manifest.has(a):sin_hoja+=1
   else:vistos[a]=true
  check(dem.manifest.has(dem.elegir(ola,1,d.rng,true)),"Jefe direccional de la ola "+str(ola))
 check(vistos.size()==dem.ESPECIES.values().filter(func(row):return not row.get("boss_only",false)).size() and sin_hoja==0,"Todos los sorteos de horda usan hojas direccionales")
 d.ronda=1;d.pendientes=1;d.elite_pendiente=false
 p.safe=999.;sim.enemies.clear()
 check(d.sacar_jefe(sim,p),"Jefe creado mediante director real")
 var e=sim.enemies.back()
 check(e.jefe_vida>=550 and dem.manifest.has(e.brutal),"Vida de jefe propia y sprite válido")
 d.resaca.reducir_vida(e,1000.);d.resaca.reducir_vida(e,1000.)
 check(e.life>e.jefe_vida*.7 and e.jefe_fase==0,"Dos golpes extremos no matan ni tumban al jefe")
 d.resaca.reducir_vida(e,1000.)
 check(e.jefe_stun>0. and e.life>0 and e.jefe_fase==1,"Primer derribo vivo sin baja")
 check(not e.get("arcade_muerte_registrada",false),"No entra al pool de ceniza")
 var t0=dem.info_frame(e,p.p,0.)
 for i in 12:sim.monsters(.065)
 var t1=dem.info_frame(e,p.p,0.)
 check(t0.frame!=t1.frame and e.jefe_stun>0.,"Reproduce primeros fotogramas de caída sin cenizas")
 d.herramienta_remate(sim,p,e)
 var herramienta=d.pickups.objetos.filter(func(x):return x.gun==Arms.DESBROZADORA and x.t==0.)
 check(herramienta.size()==1 and herramienta[0].p.distance_to(e.p)<8.,"Cae desbrozadora junto al jefe si falta herramienta")
 var pos=e.p
 for i in 45:sim.monsters(.065)
 check(e.life>0. and e.jefe_stun==0.,"Recuperación sin morir")
 while e.jefe_fase<2:d.resaca.reducir_vida(e,1000.)
 check(e.jefe_stun>0 and e.life>0,"Segundo derribo")
 for i in 50:sim.monsters(.065)
 while e.jefe_fase<3:d.resaca.reducir_vida(e,1000.)
 check(e.jefe_stun>0 and e.jefe_fase==3,"Derribo final exige remate")
 d.resaca.reducir_vida(e,100000.)
 check(e.life>0,"Disparo de daño extremo no ejecuta al jefe aturdido")
 for i in 12:sim.monsters(.065)
 # Dejar expirar el remate: el jefe revive y es posible reintentar.
 for i in 78:sim.monsters(.065)
 check(e.life>=e.jefe_vida*.23 and e.jefe_fase==2 and e.jefe_stun==0.,"Si no rematas, vuelve a levantarse")
 while e.jefe_fase<3:d.resaca.reducir_vida(e,1000.)
 for i in 12:sim.monsters(.065)
 # Recoger herramienta real y atacar desde una posición visible cercana.
 p.p=herramienta[0].p;d.pickups.actualizar(sim,p,d.botin,.2)
 check(bool(p.owned&(1<<Arms.DESBROZADORA)),"Herramienta obtenida mediante pickup real")
 var cerca=d.puntos.filter(func(q):return q.distance_to(e.p)>.65 and q.distance_to(e.p)<3. and sim.level.visible(q+Vector3.UP*1.48,e.p+Vector3.UP))
 check(not cerca.is_empty(),"Zona de remate accesible")
 if not cerca.is_empty():
  p.p=cerca[0];p.gun=Arms.DESBROZADORA;p.cool=0.;p.stage_r=0;p.swap_time=0.
  var delta:Vector3=e.p-p.p
  p.dir=Vector2(atan2(delta.x,-delta.z),atan2(.75-1.48,Vector2(delta.x,delta.z).length()))
  sim.shoot(p,Vector3(sin(p.dir.x),0,-cos(p.dir.x)),Vector3(cos(p.dir.x),0,sin(p.dir.x)))
  check(e.life==0. and d.jefe_derrotado,"Contacto real de herramienta de corte ejecuta al jefe")
 var r=d.resaca
 var pesado={"brutal":"cofrade_maza","release":0.}
 check(r.multiplicador(pesado,Arms.SIDEARM)<r.multiplicador(pesado,Arms.BRUSH),"Pesado favorece herramienta de corte")
 pesado.release=.2
 check(r.multiplicador(pesado,Arms.SHOTGUN)>1.4,"Apertura tras atacar favorece escopeta")
 check(r.multiplicador({"brutal":"paloma"},Arms.RIFLE)>r.multiplicador({"brutal":"paloma"},Arms.SIDEARM),"Fusil eficaz contra voladores")
 check(r.multiplicador({"brutal":"caballo"},Arms.LANZACOHETES)>1.3,"Explosivos eficaces contra criatura grande")
 g.queue_free();await process_frame
 print("ARCADE JEFES DIRECCIONALES · ",errores," fallos");quit(errores)
