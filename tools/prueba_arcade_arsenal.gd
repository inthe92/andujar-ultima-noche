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
 for id in [Arms.SHAKER,Arms.MINIGUN,Arms.PLASMA,Arms.BFG]:
  check(not d.pickups.ganar_arma(p,id) and not Arms.available(id,100,true),"No se concede ni equipa arma retirada: "+Arms.ARCADE_NAMES[id])
 check(p.owned==1,"Armas retiradas ausentes de inventario")

 d.superadas=9 # sellos rotos: ver prueba_arcade_sellos
 for pickup in d.pickups.objetos:
  if pickup.gun<=0:continue
  p.p=pickup.p;d.pickups.actualizar(sim,p,d.botin,.2)
  check(bool(p.owned&(1<<pickup.gun)),"Arma encontrada: "+Arms.ARCADE_NAMES[pickup.gun])
 check(p.owned==Arms.ARCADE_MASCARA,"Ocho armas propias disponibles al recoger el arsenal")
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
 # Incluso el fallback de actores manuales convierte las antiguas ofrendas en proyectiles propios.
 sim.bolts.clear()
 for k in [0,1]:
  sim.add_enemy(vecinos[0],k);var e=sim.enemies.back();e.lanzador_arcade=true;e.aim=p.p+Vector3.UP*1.08
  sim.enemy_attack(e,p,e.p.distance_to(p.p))
 check(sim.bolts.size()==2 and sim.bolts.all(func(b):return b.kind>=4 and b.has("arte_proyectil")),"Sin medallas ni ramos, incluso en enemigos de prueba legados")
 # Modelo reproducible del mejor ritmo: sin tiempos de puntería, cada
 # grupo cae inmediatamente. No equivale a partida humana medida.
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 for k in Arms.ARCADE_ACTIVAS:d.pickups.ganar_arma(p,k)
 var jefes:Dictionary={}
 var orden_jefes=true
 var jefes_rango=true
 for i in 8400:
  sim.timer+=.25
  d.actualizar(sim,.25)
  for e in sim.enemies:
   if e.get("jefe_arcade",false):
    # Los de leyenda que van en pareja salen juntos y caen de uno en uno.
    var segundo:bool=jefes.has(d.ronda) and e.has("ley") and e.get("enfurecido",false)
    orden_jefes=orden_jefes and d.pendientes==0 and (segundo or not jefes.has(d.ronda)) and d.vivos(sim)==(2 if e.has("ley") and d.leyendas.PAREJAS.has(e.brutal) and not segundo else 1)
    jefes_rango=jefes_rango and (e.lanzador_arcade or e.get("brutal_maza",false)) and e.brutal_altura>=3.0 and e.life==e.jefe_vida
    jefes[d.ronda]=e.jefe_nombre
   e.life=0.;p.kills+=1;d.baja(p,e)
  sim.enemies.clear();d.tras_tick(sim)
  if sim.finished:break
 print("RITMO IDEAL: ",sim.timer," s / ",d.superadas," olas / ",p.kills ," bajas")
 check(sim.finished and d.superadas>=20 and d.victoria and sim.timer>=1500. and sim.timer<=1980.,"Final entre 25 y 33 minutos con ejecución ideal")
 check(d.zonas.final_abierto() and p.owned==Arms.ARCADE_MASCARA,"Ciudad abierta y arsenal desbloqueado")
 check(jefes.size()==20 and orden_jefes and jefes_rango,"Un jefe gigante, de ataque propio y al final de las veinte olas")
 check(jefes.get(5,"")=="NAZARENO DEL FUEGO" and jefes.get(10,"")=="PORTADOR DEL TRONO","Dos primeros grandes finales diferenciados")
 if d.demonios.manifest.size()>=2:check(jefes.get(15,"")=="MAYORDOMO DEL CAOS" and jefes.get(20,"")=="LA FALSA VIRGEN","Jefes propios en olas 15 y 20")
 print("JEFES: ",jefes)
 g.queue_free();await process_frame
 print("ARCADE ARSENAL · ",errores," fallos");quit(errores)
