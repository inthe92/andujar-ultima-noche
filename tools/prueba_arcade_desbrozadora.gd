extends SceneTree
# Juego Arcade real; la mecánica de barrido se valida incluso sin sprites.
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
 var gun=Arms.DESBROZADORA
 check(gun==10 and Arms.ARCADE_ACTIVAS.size()==8 and Arms.ARCADE_ACTIVAS[5]==gun and Arms.BRUSH in Arms.ARCADE_ACTIVAS,"Sexta arma distinta de motosierra")
 check(not Arms.firearm(gun) and not Arms.available(gun,100,false) and Arms.available(gun,0,true),"Sólo Arcade, sin arma de fuego ni munición")
 check(p.owned==1 and p.arcade_cargas.size()==12 and p.arcade_reserva.size()==12,"Inicio pistola, arrays de 12 ranuras")
 var pickup=d.pickups.objetos.filter(func(q):return q.gun==gun)
 check(pickup.size()==1 and d.puntos.has(pickup[0].p) and not sim.level.blocked(pickup[0].p,.48),"Un pickup único y navegable")
 d.superadas=9 # sellos rotos: ver prueba_arcade_sellos
 p.p=pickup[0].p;d.pickups.actualizar(sim,p,d.botin,.2);g.reflect()
 check(p.owned&(1<<gun) and pickup[0].t<0. and g.next_gun==gun,"Recogida automática y selección")
 var recogidas=p.collect
 d.pickups.actualizar(sim,p,d.botin,100.)
 check(p.collect==recogidas and pickup[0].t<0.,"No se duplica ni regenera")
 for k in Arms.ARCADE_ACTIVAS:d.pickups.ganar_arma(p,k)
 g.reflect()
 var ev=InputEventKey.new();ev.keycode=KEY_6;ev.pressed=true;g._input(ev)
 check(g.next_gun==gun,"Tecla 6 equipa desbrozadora")
 g.touch=true
 g.pad_input.layout(g.hud.size)
 var tap=InputEventScreenTouch.new()
 tap.index=8;tap.pressed=true;tap.position=g.pad_input.buttons.weapon.get_center()
 g._input(tap);tap.pressed=false;g._input(tap)
 check(g.next_gun==Arms.LANZACOHETES,"Tocar ARMA tras sexta elige séptima")
 for i in Arms.ARCADE_ACTIVAS.size()-1:
  tap.pressed=true;g._input(tap);tap.pressed=false;g._input(tap)
 check(g.next_gun==gun,"Ciclo completo recorre arsenal hasta sexta")
 p.gun=gun;p.swap_time=0.;p.stage_r=0;p.cool=0.
 var ammo=[p.mag,p.ammo,p.reserve,p.arcade_cargas.duplicate(),p.arcade_reserva.duplicate()]
 for i in 300:
  if Arms.step(p,1./60.,gun,true,false):Arms.consume(p)
 check(p.shots>=10 and Arms.loaded(p)>0 and not Arms.can_load(p),"Ataque sostenido gratuito y sin recarga")
 check(ammo==[p.mag,p.ammo,p.reserve,p.arcade_cargas,p.arcade_reserva],"No consume munición ni repuestos")
 g.request_reload();check(not g.reload_pressed,"Recargar herramienta no activa animación de cargador")
 var rows=[]
 for i in 4:rows.append([1.5+float(i)*.15,float(i%2)*.8,1.1,.35,1.7,{"id":i}])
 rows.append([5.,0.,1.1,.35,1.7,{"id":5}])
 var contactos=Arms.trace(rows,p)
 check(contactos.size()==3 and contactos.all(func(h):return h[4]<3.2 and h[1]==48.),"Barrido cercano de hasta tres enemigos; no golpea lejos")
 p.gun=Arms.BRUSH
 check(Arms.trace(rows,p).size()==1 and Arms.cadencia(p,Arms.BRUSH)<Arms.cadencia(p,gun),"Motosierra conserva contacto único más rápido")
 p.gun=gun;p.p=d.natal
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)>1.4 and q.distance_to(p.p)<3.15 and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP))
 check(not vecinos.is_empty(),"Zona de prueba cercana y visible")
 if not vecinos.is_empty():
  sim.enemies.clear();sim.add_enemy(vecinos[0],0);var e=sim.enemies.back();e.life=100.
  var delta=e.p-p.p
  p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
  var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
  p.cool=0.;p.stage_r=0;sim.shoot(p,front,right)
  check(e.life==52. and e.cut,"Ataque real en escena causa daño de contacto y reacción correcta")
  p.cool=0.;sim.shoot(p,front,right);p.cool=0.;sim.shoot(p,front,right)
  check(e.life<=0. and e.death==Arms.CUT_DEATH,"Muerte de enemigo y registro reales")
 g.prepare();check(g.sim.players[1].owned==1,"Nueva partida vuelve a pistola")
 g.queue_free();await process_frame
 print("ARCADE DESBROZADORA · ",errores," fallos");quit(errores)
