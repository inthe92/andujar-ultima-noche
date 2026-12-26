extends SceneTree
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
const Arms=preload("res://noche/armas.gd")
var fallos:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:fallos+=1
func tap(at:Vector2):
 var e=InputEventScreenTouch.new();e.index=1;e.position=at;e.pressed=true;g._input(e)
 e.pressed=false;g._input(e)
func foto(label:String):
 if DisplayServer.get_name()=="headless":return
 g.hud.queue_redraw()
 for i in 4:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_temp_dir().path_join("arcade-checkpoint-"+label+".png"))
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 var ruta=OS.get_temp_dir().path_join("arcade-checkpoint-test-"+str(Time.get_ticks_usec())+".dat")
 g.checkpoint_arcade=Checkpoint.new(ruta)
 g.arcade_hud.records=preload("res://noche/arcade/records.gd").new(ruta+".records",ruta+".old")
 check(not g.checkpoint_disponible(),"Sin punto inicial")
 g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 p.hp=71;p.armour=39;p.owned|=(1<<Arms.SHOTGUN)|(1<<Arms.BALLESTA);p.gun=Arms.SHOTGUN;g.next_gun=p.gun
 p.mag=9;p.tube=5;p.ammo=41;p.arcade_cargas[Arms.BALLESTA]=1;p.arcade_reserva[Arms.BALLESTA]=4;p.arcade_granadas=2;p.kills=30;p.shots=44;p.collect=6
 p.p=d.natal;p.dir=Vector2(.6,-.1);g.yaw=.6;g.pitch=-.1
 d.pickups.objetos[0].t=-1.;d.pickups.objetos[7].t=15.
 if d.acciones.barriles.size()>0:d.acciones.barriles[0].vivo=false
 var caja_pos:Vector3=d.puntos.back()
 d.botin.cajas=[{"p":caja_pos,"k":0,"t":31.,"gun":Arms.SHOTGUN,"amount":2}]
 d.acciones.premios=[{"p":caja_pos,"k":0,"t":31.}]
 d.acciones.bajas=30;d.botin.normales=28;d.botin.recogidas=4
 d.puntuacion=7250;d.zonas.creditos=1850;d.combo=5;d.combo_tiempo=3.;d.mejor_combo=9;sim.timer=120.0
 d.ronda=2;d.superadas=1;d.pausa=0.;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear()
 g._physics_process(1./60.)
 var s=g.checkpoint_arcade.datos
 check(g.checkpoint_disponible() and g.checkpoint_arcade.persistido and FileAccess.file_exists(ruta),"Fin real de oleada escribe checkpoint")
 if s.is_empty():quit(1);return
 check(d.superadas==2 and s.ola==2 and d.puntuacion==7750 and s.director.puntuacion==7750 and d.zonas.creditos==1850+d.PAGA_OLEADA,"Premio otorgado una sola vez antes de guardar")
 check(s.jugador.hp==71 and s.jugador.armour==39 and s.jugador.mag==9 and s.jugador.tube==5 and s.jugador.arcade_reserva[Arms.BALLESTA]==4,"Vida, blindaje y cargadores guardados")
 check(s.jugador.gun==Arms.SHOTGUN and s.jugador.arcade_granadas==2 and s.jugador.kills==30 and s.jugador.collect==6 and s.tiempo>=120.,"Arma, granadas, bajas y tiempo guardados")
 check(s.objetos[0].t==-1. and s.objetos[7].t>0. and s.cajas.size()==1 and s.premios.size()==1,"Recogidas, espera y botín pendiente guardados")
 var disco=Checkpoint.new(ruta)
 check(disco.disponible() and disco.datos==s and disco.siguiente()==3,"Relectura de fichero local (nuevo objeto)")
 g.checkpoint_arcade=disco;g.stop("dead")
 await foto("derrota-horizontal")
 for res in [Vector2i(1053,486),Vector2i(486,1053)]:
  root.size=res;await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
  check(not g.checkpoint_rect(0).intersects(g.checkpoint_rect(1)) and Rect2(Vector2.ZERO,g.hud.size).encloses(g.checkpoint_rect(1)),"Botones sin solapamiento "+str(res))
 tap(g.checkpoint_rect(0).get_center())
 sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(g.state=="play" and p.hp==71 and p.armour==39 and d.superadas==2 and d.ronda==2 and d.restantes(sim)==0,"Toque desde muerte reanuda descanso")
 check(d.puntuacion==7750 and d.zonas.creditos==1850+d.PAGA_OLEADA and d.pickups.objetos[0].t==-1. and not d.acciones.barriles[0].vivo and d.botin.cajas.size()==1,"No duplica premio, arma ni barril")
 check(p.gun==Arms.SHOTGUN and p.tube==5 and p.ammo==41 and p.arcade_cargas[Arms.BALLESTA]==1 and g.next_gun==p.gun and p.p.distance_to(s.pos)<.5,"Equipo y posición correctos")
 d.actualizar(sim,1.3)
 check(d.ronda==3 and d.superadas==2 and d.pendientes>0 and not d.jefe_derrotado,"Empieza siguiente oleada, no revive jefe")
 # Volver a abrir título y probar el camino real tras la 19.
 d.ronda=19;d.superadas=18;d.pausa=0.;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();p.hp=55
 d.tras_tick(sim)
 check(g.checkpoint_arcade.guardar(sim),"Checkpoint de oleada 19")
 g.checkpoint_arcade=Checkpoint.new(ruta);g.stop("dead");g.prepare();g.state="title"
 await foto("titulo-vertical")
 root.size=Vector2i(1053,486);await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 await foto("titulo-horizontal")
 tap(g.checkpoint_rect(0).get_center())
 sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(g.state=="play" and d.ronda==19 and d.superadas==19 and p.hp==55,"Título continúa desde la 19")
 d.pausa=1.2;d.actualizar(sim,1.3)
 check(d.iglesia and d.ronda==20 and d.pendientes>0 and p.hp==55,"San Miguel y oleada 20 conservan vida")
 d.superadas=20;d.victoria=true;sim.finished=true;g.reflect()
 check(g.state=="won" and not FileAccess.file_exists(ruta) and not g.checkpoint_disponible(),"Victoria elimina el checkpoint finito")
 # Crear otra partida de QA, guardar y elegir explícitamente nueva.
 g.prepare();g.state="play";g.begin();sim=g.sim;d=sim.arcade;d.ronda=1;d.superadas=0;d.pendientes=0;d.pausa=0.;d.jefe_derrotado=true;sim.enemies.clear();d.tras_tick(sim)
 check(g.checkpoint_arcade.guardar(sim),"Siguiente partida tiene un único punto")
 g.stop("dead");tap(g.checkpoint_rect(1).get_center())
 check(g.state=="play" and g.sim.arcade.ronda==0 and not FileAccess.file_exists(ruta),"Nueva partida borra el punto antiguo")
 var f=FileAccess.open(ruta,FileAccess.WRITE);f.store_var({"version":1,"ola":2});f.close()
 check(not Checkpoint.new(ruta).disponible(),"Archivo parcial/corrupto ignorado")
 DirAccess.remove_absolute(ruta)
 if FileAccess.file_exists(ruta+".records"):DirAccess.remove_absolute(ruta+".records")
 g.queue_free();await process_frame
 print("ARCADE CHECKPOINT · ",fallos," fallos");quit(fallos)
