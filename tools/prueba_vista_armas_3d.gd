extends SceneTree
# --script res://tools/prueba_vista_armas_3d.gd -- --centro --solo --historia
var errors:=0
var g
var p
func _initialize():run.call_deferred()
func check(ok:bool,msg:String)->void:
 print("OK " if ok else "FALLO ",msg)
 if not ok:errors+=1
func key(k:Key)->void:
 var e:=InputEventKey.new()
 e.keycode=k;e.pressed=true
 g._input(e)
func shot(on:bool)->void:
 var e:=InputEventMouseButton.new()
 e.button_index=MOUSE_BUTTON_LEFT;e.pressed=on
 g._input(e)
func tick(times:int=1)->void:
 for i in range(times):
  g._physics_process(1./60.)
  g.update_view()
  g.vista_armas._process(1./60.)
func snap(tag:String)->void:
 if DisplayServer.get_name()=="headless":return
 for i in range(5):await RenderingServer.frame_post_draw
 var file_="/tmp/mountains-vista-armas-"+tag+".png"
 check(root.get_texture().get_image().save_png(file_)==OK,"Captura "+file_)
func run()->void:
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.begin();g.muted=true;g.automatic=false;g.touch=false;g.map=false
 p=g.sim.players[1]
 # Escenario controlado: no habilita armas en una partida guardada.
 p.owned=3;p.mag=8;p.balas=12;p.ammo=8;p.tube=4;p.gun=0
 p.safe=5.
 g.next_gun=0
 g.arsenal=3
 var m=g.sim.rescue
 m.change(m.VOCES)
 m.elapsed_act=8.;m.banner=0.;m.aviso_hasta=-1.
 p.p=g.district.place([538,606])
 g.yaw=2.38;g.pitch=-.08
 p.dir=Vector2(g.yaw,g.pitch)
 g.reflect();g.update_view()
 var fx=g.get_node_or_null("Atmosfera")
 if fx and is_instance_valid(fx.proximas):fx.proximas.espera=0.;fx.proximas.actualizar(.4,g.city.cam)
 g.vista_armas._process(1./60.)
 check(g.vista_armas.visible and g.vista_armas.actual==0,"Pistola visible en escena real")
 var meshes=g.vista_armas.equipos[0].find_children("*","MeshInstance3D",true,false)
 check(meshes.size()>2 and g.vista_armas.equipos[0].find_children("*","Sprite3D",true,false).is_empty(),"Arma y manos en geometría, sin Sprite3D")
 await snap("pistola")
 var antes=p.shots
 shot(true);tick();shot(false);tick()
 check(p.shots>antes,"Clic real provoca disparo")
 check(g.vista_armas.flashes[0].visible,"Destello 3D del disparo")
 await snap("disparo")
 tick(20)
 var brazos=g.vista_armas.manos_i[0]
 var muñeca:int=brazos.sk.find_bone("Hand_L_016")
 var reposo:Vector3=brazos.sk.get_bone_global_pose(muñeca).origin
 key(KEY_R);tick(24)
 check(p.stage_r==g.Arms.MAG,"Tecla R inicia recarga")
 check(brazos.sk.get_bone_global_pose(muñeca).origin.distance_to(reposo)>.005 and brazos.clip=="Reload_easy","La mano de apoyo anima recarga")
 await snap("recarga")
 tick(16);await snap("recarga-mano")
 tick(10);await snap("recarga-final")
 tick(32);key(KEY_2);tick(16)
 check(p.gun==1 and g.vista_armas.actual==1,"Cambio real a escopeta")
 var escopeta=g.vista_armas.manos_i[1]
 check(escopeta.triangulos_derecha>0 and escopeta.triangulos_derecha<escopeta.triangulos_originales*.65,"Escopeta: una sola mano, malla filtrada por huesos")
 print("Triángulos mano derecha ",escopeta.triangulos_derecha," / ",escopeta.triangulos_originales)
 await snap("escopeta")
 # Giro y movimiento de cámara sin desplazar el jugador.
 var antes_pos:Vector3=g.vista_armas.equipos[1].position
 g.yaw+=.12;g.vista_armas._process(1./60.)
 check(antes_pos.distance_to(g.vista_armas.equipos[1].position)>.001,"Inercia de cámara")
 g.map=true;g.vista_armas._process(1./60.);check(not g.vista_armas.visible,"Mapa oculta arma")
 g.map=false
 # Comprobación de los demás modelos en la misma función: no toca simulación.
 for i in [2,3,4,5]:
  g.vista_armas._crear(i)
  check(g.vista_armas.equipos[i].find_children("*","MeshInstance3D",true,false).size()>4,"Equipo 3D "+str(i))
 if DisplayServer.get_name()!="headless":
  g.touch=true
  root.size=Vector2i(486,864);g.fit_window();g.update_view();g.vista_armas._process(1./60.);await snap("vertical")
 print("VISTA ARMAS 3D · ",errors," fallos")
 g.queue_free();await process_frame
 quit(errors)
