extends SceneTree
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func escribir(path:String,datos:Dictionary):
 var file=FileAccess.open(path,FileAccess.WRITE);file.store_var(datos);file.close()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin();var s=g.sim;var d=s.arcade
 var path=OS.get_temp_dir().path_join("arcade-compat-"+str(Time.get_ticks_usec())+".dat");g.checkpoint_arcade=Checkpoint.new(path)
 d.ronda=2;d.superadas=1;d.pausa=0.;d.pendientes=0;d.jefe_derrotado=true;s.enemies.clear();d.tras_tick(s)
 d.pickups.objetos[0].t=-1.;s.players[1].hp=63
 check(g.checkpoint_arcade.guardar(s),"Guardar punto válido de oleada 3")
 if not g.checkpoint_arcade.disponible():quit(1);return
 var original=g.checkpoint_arcade.datos.duplicate(true)
 var desplazado=original.duplicate(true);desplazado.objetos[0].p+=Vector3(1.,0.,0.)
 escribir(path,desplazado);g.checkpoint_arcade=Checkpoint.new(path);g.stop("title");g.prepare();g.state="title"
 g.iniciar_arcade(true)
 check(g.state=="play" and g.sim.arcade.ronda==2 and g.sim.players[1].hp==63 and g.sim.arcade.pickups.objetos[0].t==-1. and FileAccess.file_exists(path),"Desplazamiento pequeño migra ola, equipo y recogida consumida")
 # Las armas han cambiado de calle: se reconocen por cuál son.
 var antiguo=original.duplicate(true);var sitio=antiguo.objetos[0].p;antiguo.objetos[0].p=antiguo.objetos[3].p;antiguo.objetos[3].p=sitio
 escribir(path,antiguo);g.checkpoint_arcade=Checkpoint.new(path);g.stop("title");g.prepare();g.state="title"
 g.iniciar_arcade(true)
 check(g.state=="play" and g.sim.arcade.pickups.objetos[0].t==-1. and g.sim.arcade.pickups.objetos[3].t==original.objetos[3].t,"Un guardado con las armas en otras calles continúa")
 var suelto=range(original.objetos.size()).filter(func(i):return original.objetos[i].gun<0)[0]
 var incompatible=original.duplicate(true);incompatible.objetos[suelto].p+=Vector3(100.,0.,0.)
 escribir(path,incompatible);g.checkpoint_arcade=Checkpoint.new(path);g.stop("title");g.prepare();g.state="title"
 g.iniciar_arcade(true)
 check(g.state=="title" and g.checkpoint_disponible() and FileAccess.file_exists(path) and g.menu_arcade.aviso.contains("CONSERVADO"),"Mapa incompatible no inicia partida ni destruye guardado; avisa")
 check(Checkpoint.new(path).datos==incompatible,"Guardado previo intacto byte a byte lógico")
 DirAccess.remove_absolute(path)
 g.queue_free();await process_frame
 print("ARCADE CHECKPOINT COMPATIBLE · ",errores," fallos");quit(errores)
