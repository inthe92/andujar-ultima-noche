extends SceneTree
const Model=preload("res://noche/viewmodel/modelos.gd")
var errores:=0
var g
var fx
var p
func _initialize():run.call_deferred()
func check(ok:bool,etiqueta:String):
 print("OK " if ok else "FALLO ",etiqueta)
 if not ok:errores+=1
func colocar(at:Vector3,tag:String)->void:
 p.p=at;g.reflect();g.update_view()
 fx.red.actualizar_rebote()
 fx.proximas.espera=0.;fx.proximas.actualizar(.5,g.camera)
 for i in 35:g.vista_armas._process(.05)
 print(tag," · calor ",g.vista_armas.calor_local," · energía ",g.vista_armas.iluminacion.light_energy," · color ",g.vista_armas.iluminacion.light_color)
 if DisplayServer.get_name()!="headless":
  for i in 5:await RenderingServer.frame_post_draw
  var err=root.get_texture().get_image().save_png("/tmp/mountains-luz-manos-"+tag+".png")
  check(err==OK,"Captura "+tag)
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false)
 g.begin();g.muted=true;g.automatic=false;g.touch=false;g.map=false
 p=g.sim.players[1];p.owned=3;p.mag=7;p.balas=12;p.gun=0
 g.next_gun=0;g.arsenal=3;g.yaw=2.38;g.pitch=-.08;p.dir=Vector2(g.yaw,g.pitch)
 g.sim.rescue.change(g.sim.rescue.VOCES)
 g.sim.rescue.elapsed_act=8.;g.sim.rescue.banner=0.;g.sim.rescue.aviso_hasta=-1.
 await process_frame;await process_frame
 fx=g.get_node("Atmosfera");fx.set_process(false)
 var vm=g.vista_armas
 var origen:Vector3=g.district.place([538,606]);var alto=origen;var bajo=origen
 var maximo:=-1.;var minimo:=2.
 var offset=Vector3(sin(g.yaw),0,-cos(g.yaw))*.55
 for q in g.district.reachable:
  if q.distance_to(origen)>90. or g.district.blocked(q,.48):continue
  var pix=vm.leer_calor(fx.red.mapa,q+offset)
  var fuego=vm.leer_calor(g.district.sin_farolas,q+offset).r
  if pix.r>maximo and pix.g>.99 and fuego<.018:maximo=pix.r;alto=q
  if pix.r<minimo:minimo=pix.r;bajo=q
 check(maximo>minimo+.12,"Puntos reales con diferencias de iluminación")
 await colocar(bajo,"sombra")
 var oscura:float=vm.iluminacion.light_energy
 var fria:Color=vm.iluminacion.light_color
 await colocar(alto,"farola")
 var clara:float=vm.iluminacion.light_energy
 var calida:Color=vm.iluminacion.light_color
 check(clara>oscura+.22,"Rebote de la calle cambia la energía")
 check(calida.r>fria.r and calida.b<fria.b,"El color cambia según fuente cercana")
 check(vm.iluminacion.light_cull_mask==Model.LAYER and vm.destello_luz.light_cull_mask==Model.LAYER,"Rebote y destello solo iluminan manos y armas")
 # Comparar la respuesta al oscilar la red en la misma ubicación.
 var valores=[]
 for i in 24:
  fx.red.avanzar(.5);vm.muestrear_entorno();valores.append(vm.fuerza_rebote)
 print("PULSO ",valores.min()," a ",valores.max())
 check(valores.max()-valores.min()>.025,"La oscilación eléctrica llega al viewmodel")
 p.gun=1;p.tube=4;p.ammo=8;g.next_gun=1;g.reflect();g.update_view();await colocar(alto,"escopeta")
 check(vm.actual==1,"Las mismas luces afectan al otro equipo")
 print("LUZ VISTA ARMAS · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
