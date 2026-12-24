extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const DT=1./120.
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func _initialize():run.call_deferred()
func tick(sim,p,down:bool):
 if Arms.step(p,DT,p.gun,down,false):sim.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var gun=Arms.DOBLE
 var v=Vista.new()
 check(v.disponible(gun),"Animaciones propias de la escopeta doble disponibles")
 d.pickups.ganar_arma(p,gun);p.gun=gun;p.cool=0.;p.stage_r=0;p.swap_time=0.;p.was_down=false
 p.arcade_cargas[gun]=2;p.arcade_reserva[gun]=4;p.arcade_caos=true;p.arcade_ritmo=2.
 var inicial=p.shots
 tick(sim,p,true)
 check(p.shots==inicial+1 and p.arcade_cargas[gun]==1 and v.fotograma(p,gun,0.)=="destello","Primer toque dispara un cartucho incluso en Caos")
 var vistos=[]
 for i in 95:
  tick(sim,p,i%2==1)
  var frame=v.fotograma(p,gun,float(i)*DT)
  if frame not in vistos:vistos.append(frame)
  if i==10:p.arcade_caos=false
 check(p.shots==inicial+1 and p.arcade_cargas[gun]==1,"95 ticks de spam no reinician ni acortan el primer ciclo")
 check(vistos.has("retroceso") and vistos.has("recobra") and vistos.has("reposo"),"Retroceso y recuperación completos antes de otro disparo")
 # Un toque nuevo, después del ciclo bloqueado, consume el último cartucho.
 tick(sim,p,false)
 for i in 10:tick(sim,p,false)
 tick(sim,p,true)
 check(p.shots==inicial+2 and p.arcade_cargas[gun]==0,"Segundo toque válido consume el segundo cartucho")
 var recarga=[]
 for i in 240:
  tick(sim,p,i%2==1)
  if p.stage_r>0:
   var frame=v.fotograma(p,gun,float(i)*DT)
   if frame not in recarga:recarga.append(frame)
  if p.stage_r==0 and p.arcade_cargas[gun]==2:break
 check(p.shots==inicial+2 and p.arcade_cargas[gun]==2 and p.arcade_reserva[gun]==2,"No hay tercer disparo sin completar recarga y consumir reserva")
 check(recarga.has("abre") and recarga.has("inserta") and recarga.has("cierra") and recarga.has("lista"),"Se reproduce recarga completa de la doble")
 p.gun=Arms.SIDEARM;p.cool=0.;p.stage_r=0;p.was_down=false;p.mag=15
 var previo=p.shots
 for i in 120:tick(sim,p,true)
 check(p.shots==previo+1 and p.mag==14,"Mantener botón no convierte pistola en automática")
 d.pickups.ganar_arma(p,Arms.RIFLE);p.gun=Arms.RIFLE;p.rifle=30;p.cool=0.;p.stage_r=0;p.was_down=false
 previo=p.shots
 for i in 120:tick(sim,p,true)
 check(p.shots>previo+5 and p.rifle<24,"Fusil conserva ráfaga automática al mantener")
 g.queue_free();await process_frame
 print("ARCADE CICLO DISPARO · ",errores," fallos");quit(errores)
