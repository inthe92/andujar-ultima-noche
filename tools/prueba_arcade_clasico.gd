extends SceneTree
const C=preload("res://noche/arcade/clasico.gd")
const Arms=preload("res://noche/armas.gd")
var errores=0
var g
class Vis:
 extends RefCounted
 var visible_ok=true
 func visible(_a:Vector3,_b:Vector3)->bool:return visible_ok
class Dummy:
 extends RefCounted
 var level=Vis.new()
 var enemies=[]
 var arcade=null
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var fake=Dummy.new()
 var p={"p":Vector3.ZERO,"gun":Arms.SIDEARM,"arcade_eye":1.48}
 var e={"p":Vector3(0,3,-8),"life":20,"k":0,"brutal_altura":1.0,"brutal_radio":.5}
 fake.enemies=[e]
 check(C.direccion_disparo(fake,p,Vector2.ZERO).y>.1,"Altura objetivo superior")
 e.p=Vector3(0,-2,-8)
 check(C.direccion_disparo(fake,p,Vector2.ZERO).y<-.1,"Altura objetivo inferior")
 fake.level.visible_ok=false
 check(C.direccion_disparo(fake,p,Vector2.ZERO)==Vector2.ZERO,"No corrige a través de obstáculos")
 fake.level.visible_ok=true;e.p=Vector3(2,3,-8)
 check(C.direccion_disparo(fake,p,Vector2.ZERO)==Vector2.ZERO,"No gira ni corrige fuera de silueta horizontal")
 e.p=Vector3(0,3,-80)
 check(C.direccion_disparo(fake,p,Vector2.ZERO)==Vector2.ZERO,"No corrige fuera de alcance")
 var profile="user://qa_clasico_"+str(Time.get_ticks_usec())+".cfg"
 var c=C.new(true,profile)
 check(not c.activo and c.cambiar() and C.new(true,profile).activo,"Opcional, preferencia persiste")
 c.cambiar()
 check(not C.new(true,profile).activo,"Desactivación persistente")
 DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
 root.size=Vector2i(1280,590)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var sim=g.sim;var d=sim.arcade;var player=sim.players[1]
 player.safe=999.;d.pausa=500.;d.ronda=0
 check(not g.clasico_arcade.activo,"Normal por defecto")
 g.rotate_aim(Vector2(.25,.35))
 check(absf(g.pitch)>.05,"Normal mantiene giro vertical")
 g.clasico_arcade.cambiar()
 check(g.clasico_arcade.activo and g.pitch==0. and g.pad_input.clasico,"Conmutación inmediata")
 var yaw=g.yaw
 g.rotate_aim(Vector2(.25,.35))
 check(g.pitch==0. and absf(g.yaw-yaw)>.1,"Clásico gira sólo horizontalmente")
 g.aplicar_giroscopio(Vector2(.1,.4))
 check(g.pitch==0.,"Giroscopio no inclina la vista clásica")
 var key=InputEventKey.new()
 key.keycode=KEY_SPACE;key.pressed=true
 g._input(key)
 var pad=InputEventJoypadButton.new()
 pad.button_index=JOY_BUTTON_A;pad.pressed=true
 g._input(pad)
 check(not g.jump,"Teclado y mando no activan salto")
 g.pad_input.press_arcade(91,g.pad_input.centers.jump,false)
 check(g.pad_input.jump_id<0,"Táctil no ofrece salto manual")
 g.pad_input.release(91)
 g.pitch=.8;g.update_view()
 check(absf(g.camera.rotation.x)<.001 and g.pitch==0.,"Cámara mantiene nivel")
 var puerta=g.entrada_san_miguel()
 check(not sim.level.blocked(puerta,.34),"Acceso iglesia transitable a nivel del suelo")
 player.p=Vector3(-20,0,108.7);g.actualizar_puerta_arcade()
 player.p=puerta;g.actualizar_puerta_arcade()
 check(sim.visita_iglesia,"Entrada clásica a iglesia sin salto")
 if sim.visita_iglesia:g.salir_visita_arcade()
 g.clasico_arcade.cambiar()
 check(not g.clasico_arcade.activo and not g.pad_input.clasico,"Volver al modo normal")
 g.rotate_aim(Vector2(.1,.25))
 check(absf(g.pitch)>.05,"Normal vuelve a aceptar pitch")
 print("ARCADE CLASICO · ",errores," fallos")
 quit(errores)
