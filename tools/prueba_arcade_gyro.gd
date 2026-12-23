extends SceneTree
# Misma escena que la versión web, con muestras de sensor simuladas.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sensor=g.giroscopio
 check(g.arcade_mode and g.touch and not sensor.disponible,"Nativo no intenta obtener sensor web; táctil normal")
 check(sensor.procesar_muestra("1,-1")==Vector2(.14,-.14),"Cap defensivo del motor")
 check(sensor.procesar_muestra("null,inf")==Vector2.ZERO and sensor.procesar_muestra("0.1")==Vector2.ZERO,"Rechaza entradas imposibles")
 var yaw=g.yaw;var pitch=g.pitch;g.pad_input.invert=false
 g.aplicar_giroscopio(sensor.procesar_muestra("0.05,-0.04"))
 check(is_equal_approx(g.yaw,wrapf(yaw+.05,-PI,PI)) and is_equal_approx(g.pitch,pitch+.04),"Giro fino llega a la cámara de la escena real")
 var a=g.pad_input.centers.fire
 g.pad_input.press(1,a,false)
 var disparos=g.sim.players[1].shots
 var dir=g.yaw
 g.aplicar_giroscopio(Vector2(.03,0))
 for i in 12:g._physics_process(1./60.)
 check(g.sim.players[1].shots>disparos and absf(g.yaw-dir)>.01 and g.pad_input.fire_id==1,"Giroscopio coexiste con disparo sostenido")
 g.pad_input.release(1)
 g.pad_input.invert=true;pitch=g.pitch
 g.aplicar_giroscopio(Vector2(0,.05))
 check(is_equal_approx(g.pitch,pitch+.05),"Respeta invertir eje vertical")
 g.pad_input.invert=false
 g.stop("pause");yaw=g.yaw;pitch=g.pitch
 g.aplicar_giroscopio(Vector2(.1,.1))
 check(g.yaw==yaw and g.pitch==pitch,"Pausa ignora muestras")
 g.begin();g.touch=false;g.aplicar_giroscopio(Vector2(.1,.1))
 check(g.yaw==yaw and g.pitch==pitch,"PC no mueve cámara por sensor")
 g.queue_free();await process_frame
 print("ARCADE GIROSCOPIO · ",errores," fallos");quit(errores)
