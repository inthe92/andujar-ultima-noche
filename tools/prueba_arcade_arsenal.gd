extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 check(p.owned==1 and p.gun==0 and g.arsenal==1 and g.next_gun==0,"Solo pistola al empezar")
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":9,"reload":false}
 sim.step({1:inp},1./60.)
 check(p.gun==0,"No equipa arma retirada")
 for id in [Arms.SHAKER,Arms.REVOLVER,Arms.MINIGUN,Arms.PLASMA,Arms.BFG]:
  check(not d.pickups.ganar_arma(p,id) and not Arms.available(id,100,true),"No se concede ni equipa arma retirada: "+Arms.ARCADE_NAMES[id])
 check(p.owned==1,"Armas retiradas ausentes de inventario")

 for pickup in d.pickups.objetos:
  if pickup.gun<=0:continue
  p.p=pickup.p;d.pickups.actualizar(sim,p,d.botin,.2)
  check(bool(p.owned&(1<<pickup.gun)),"Arma encontrada: "+Arms.ARCADE_NAMES[pickup.gun])
 check(p.owned==Arms.ARCADE_MASCARA,"Siete armas propias disponibles al recoger el arsenal")
 g.reflect()
 for i in Arms.ARCADE_ACTIVAS.size():
  var ev=InputEventKey.new();ev.keycode=KEY_1+i;ev.pressed=true
  g._input(ev)
  check(g.next_gun==Arms.ARCADE_ACTIVAS[i],"Tecla %d elige arma propia"%(i+1))
 for i in 12:
  g.swap(1)
  check(g.next_gun in Arms.ARCADE_ACTIVAS,"Ciclo omite ranuras retiradas")

 p.p=d.natal
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<16. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 for k in [Arms.DOBLE]:
  sim.enemies.clear();sim.add_enemy(vecinos[0],0);var e=sim.enemies.back()
  e.life=10000.
  p.gun=k;p.cool=0.;p.stage_r=0
  var delta=e.p-p.p
  p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
  var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
  var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
  sim.shoot(p,front,right)
  check(e.life<10000. and Arms.loaded(p)==Arms.ARCADE_CARGA[k]-1,"Ataque real y munición de "+Arms.ARCADE_NAMES[k])
  p.cool=0.;p.arcade_cargas[k]=0
  var esperado=mini(Arms.ARCADE_CARGA[k],p.arcade_reserva[k])
  for i in 120:Arms.step(p,1./60.,k,false,true)
  check(Arms.loaded(p)==esperado,"Recarga arcade de "+Arms.ARCADE_NAMES[k])
  if g.vista_brutal.cargar():check(g.vista_brutal.disponible(k),"Arte local "+Arms.ARCADE_NAMES[k])
 # Los dos tipos de ofrenda vuelven como proyectiles de enemigos.
 sim.bolts.clear()
 for k in [0,1]:
  sim.add_enemy(vecinos[0],k);var e=sim.enemies.back();e.lanzador_arcade=true;e.aim=p.p+Vector3.UP*1.08
  sim.enemy_attack(e,p,e.p.distance_to(p.p))
 check(sim.bolts.size()==2 and sim.bolts[0].kind==Clan.MEDALLA and sim.bolts[1].kind==Clan.RAMO,"Medalla y ramo son proyectiles reales")
 # Modelo reproducible del mejor ritmo: sin tiempos de puntería, cada
 # grupo cae inmediatamente. No equivale a partida humana medida.
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 for k in Arms.ARCADE_ACTIVAS:d.pickups.ganar_arma(p,k)
 var jefes:Dictionary={}
 var orden_jefes=true
 var jefes_rango=true
 for i in 6000:
  sim.timer+=.25
  d.actualizar(sim,.25)
  for e in sim.enemies:
   if e.get("jefe_arcade",false):
    orden_jefes=orden_jefes and d.pendientes==0 and d.vivos(sim)==1 and not jefes.has(d.ronda)
    jefes_rango=jefes_rango and e.lanzador_arcade and e.brutal_altura>=3.0 and e.life==e.jefe_vida
    jefes[d.ronda]=e.jefe_nombre
   p.kills+=1;d.baja(p,e)
  sim.enemies.clear();d.tras_tick(sim)
  if sim.finished:break
 print("RITMO IDEAL: ",sim.timer," s / ",d.superadas," olas / ",p.kills ," bajas")
 check(sim.finished and d.superadas>=20 and d.victoria and sim.timer>=1100. and sim.timer<=1250.,"Final cerca de 20 minutos con ejecución ideal")
 check(d.zonas.final_abierto() and p.owned==Arms.ARCADE_MASCARA,"Ciudad abierta y arsenal desbloqueado")
 check(jefes.size()==20 and orden_jefes and jefes_rango,"Un jefe gigante, de ataque a distancia y al final de las veinte olas")
 check(jefes.get(5,"")=="REY DE LA ROMERÍA" and jefes.get(10,"")=="REY DE LA ROMERÍA","Rey de la Romería conserva sus dos grandes finales")
 if d.demonios.manifest.size()>=2:check(jefes.get(15,"")=="CAPATAZ DEL INFIERNO" and jefes.get(20,"")=="SEÑORA DE LAS BRASAS","Jefes propios en olas 15 y 20")
 print("JEFES: ",jefes)
 g.queue_free();await process_frame
 print("ARCADE ARSENAL · ",errores," fallos");quit(errores)
