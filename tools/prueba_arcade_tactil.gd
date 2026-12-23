extends SceneTree
# Ejecución reproducible: --headless --path . --script res://tools/prueba_arcade_tactil.gd -- --centro --arcade --tactil --solo
const Arms=preload("res://noche/armas.gd")
var errores=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func toque(id:int,pos:Vector2,pressed=true,cancel=false):
 var ev=InputEventScreenTouch.new()
 ev.index=id;ev.position=pos;ev.pressed=pressed;ev.canceled=cancel
 g._input(ev)
func arrastra(id:int,pos:Vector2,rel=Vector2.ZERO):
 var ev=InputEventScreenDrag.new()
 ev.index=id;ev.position=pos;ev.relative=rel
 g._input(ev)
func boton(id:int,key:String):
 var p=g.pad_input.buttons[key].get_center()
 toque(id,p);toque(id,p,false)
func foto(label:String):
 if DisplayServer.get_name()=="headless":return
 g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-tactil-"+label+".png")
func run():
 root.size=Vector2i(1280,590)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 var pad=g.pad_input
 check(g.arcade_mode and g.touch and pad.arcade and g.hud.size.x>g.hud.size.y,"Modo táctil explícito, paisaje lógico real")
 if g.state=="title":
  toque(99,g.hud.size*.5);toque(99,g.hud.size*.5,false)
 else:g.begin()
 check(g.state=="play","Toque inicia partida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 # Simulación aislada sin bajas ni daño para medir tres dedos y controles.
 p.safe=999.;d.pausa=500.;d.ronda=0
 var m=pad.centers.move;var aimed=Vector2(g.hud.size.x*.62,g.hud.size.y*.32);var f=pad.centers.fire
 toque(3,m);arrastrar_movimiento(pad,m)
 check(pad.move_id==3 and pad.stick.length()>.30 and pad.stick.length()<.90 and pad.stick.y<0.,"Joystick analógico por ID, no solo booleano")
 var yaw_inicial=g.yaw;var pitch_inicial=g.pitch
 toque(7,aimed);arrastra(7,aimed+Vector2(45,24))
 check(pad.aim_id==7 and absf(g.yaw-yaw_inicial)>.08 and absf(g.pitch-pitch_inicial)>.02,"Arrastre independiente gira horizontal y vertical")
 toque(12,f)
 check(pad.fire_id==12 and pad.move_id==3 and pad.aim_id==7,"Tres dedos simultáneos independientes")
 g.reflect();g.update_view();await foto("landscape")
 var initial=p.p;var tiros=p.shots
 for i in 32:g._physics_process(1./60.)
 check(p.shots>tiros and p.p.distance_to(initial)>.15,"Movimiento y disparo sostenido funcionan en simulación real")
 var giro=g.yaw
 arrastra(12,f+Vector2(32,0))
 check(absf(g.yaw-giro)<.00001,"Dedo de fuego no añade giro si otro apunta")
 var mouse=InputEventMouseButton.new()
 mouse.device=InputEvent.DEVICE_ID_EMULATION;mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=true;mouse.position=f
 g._input(mouse)
 check(not g.firing,"Mouse emulado no duplica el gatillo")
 toque(12,f,false,true)
 check(pad.fire_id<0 and not pad.firing_now() and pad.move_id==3 and pad.aim_id==7,"Cancelar fuego libera solo su dedo y elimina tiro pendiente")
 toque(3,m,false);check(pad.move_id<0 and pad.stick==Vector2.ZERO and pad.aim_id==7,"Soltar joystick mantiene dedo de cámara")
 toque(7,aimed,false);check(pad.aim_id<0,"Soltar segundo dedo libera cámara")
 # El dedo de fuego también apunta si no hay segundo dedo de cámara.
 giro=g.yaw;toque(13,f);arrastra(13,f+Vector2(35,0));check(absf(g.yaw-giro)>.05,"Disparar y apuntar con un solo pulgar")
 toque(13,f,false,true)
 var saltos=p.leaps
 toque(15,pad.centers.jump);check(g.jump,"Botón SALTO encola el salto")
 for i in 2:g._physics_process(1./60.)
 toque(15,pad.centers.jump,false)
 check(p.leaps>saltos,"Botón SALTO provoca salto físico")
 for i in 90:g._physics_process(1./60.)
 p.mag=2;boton(17,"reload")
 check(g.reload_pressed,"Recarga mediante botón real")
 g.reload_pressed=false
 d.resaca.nivel=2;d.resaca.desbloquear_armas(p);g.reflect()
 boton(18,"weapon")
 check(g.next_gun==Arms.SHOTGUN,"Cambiar arma cicla una desbloqueada")
 boton(19,"extra")
 check(pad.opciones_abiertas,"Panel adicional accesible")
 await foto("acciones")
 var arsenal_pos=pad.extras.arsenal.get_center()
 toque(20,arsenal_pos);toque(20,arsenal_pos,false)
 check(pad.arsenal_abierto,"Selector directo de armas")
 await foto("arsenal")
 var pistol=pad.armas[0].get_center()
 toque(21,pistol);toque(21,pistol,false)
 check(g.next_gun==Arms.SIDEARM and not pad.arsenal_abierto,"Selección directa vuelve al arma elegida")
 boton(22,"extra")
 var gran=pad.extras.grenade.get_center();toque(23,gran);toque(23,gran,false)
 check(g.acciones_pulsadas.get("grenade",false),"Petardo accesible sin teclado")
 g.acciones_pulsadas.clear()
 boton(24,"extra")
 var zoom=pad.extras.ads.get_center();toque(25,zoom);toque(25,zoom,false)
 check(pad.apuntando,"Apuntado alternable")
 g._physics_process(1./60.)
 check(p.arcade_ads,"Apuntado alternable llega a simulación")
 # La elección de nivel no cae en el manejo de ratón ni activa disparo.
 d.resaca.xp=d.resaca.coste()
 d.resaca.elegir_ofertas()
 await foto("mejoras")
 var eleccion=d.resaca.ofertas[2]
 var rango=d.resaca.rangos[eleccion] if eleccion<d.resaca.rangos.size() else -1
 toque(26,Vector2(g.hud.size.x*.83,g.hud.size.y*.52));toque(26,Vector2(g.hud.size.x*.83,g.hud.size.y*.52),false)
 check(not d.resaca.pendiente() and (rango<0 or d.resaca.rangos[eleccion]==rango+1),"Tocar tarjeta elige mejora exacta")
 var cercanos=d.puntos.filter(func(q):return d.zonas.cerca(q))
 check(not cercanos.is_empty(),"Acceso de créditos alcanzable")
 if not cercanos.is_empty():
  p.p=cercanos[0];d.zonas.creditos=d.zonas.precio()+5;d.superadas=d.zonas.requisito()
  boton(27,"interact")
  check(d.zonas.zona==1 and d.zonas.creditos==5,"Botón ABRIR compra acceso con créditos reales")
 toque(30,pad.centers.move);arrastra(30,pad.centers.move-Vector2(0,30))
 boton(31,"pause")
 check(g.state=="pause" and pad.move_id<0 and pad.stick==Vector2.ZERO,"Pausa libera todos los controles")
 var continuar=pad.menu.resume.get_center();toque(32,continuar);toque(32,continuar,false)
 check(g.state=="play","Pausa regresa con toque directo")
 toque(33,pad.centers.fire);g.lost_focus()
 check(g.state=="pause" and pad.fire_id<0 and not pad.firing_now(),"Perder foco pausa y limpia fuego")
 toque(34,pad.menu.resume.get_center());toque(34,pad.menu.resume.get_center(),false)
 g.state="won";sim.finished=true
 var infinito=pad.rect_fin(0).get_center()
 toque(35,infinito);toque(35,infinito,false)
 check(g.state=="play" and not sim.finished,"Victoria permite modo infinito con toque")
 g.state="dead"
 var otra=pad.rect_fin(2).get_center()
 toque(36,otra);toque(36,otra,false)
 check(g.state=="play" and g.sim.arcade.zonas.zona==0,"Fin de partida permite volver a jugar con toque")
 # Verificación de layout en dos relaciones de aspecto y giro/cancelación.
 pad.layout(Vector2(1168,540))
 var fin=pad.size.y-pad.limite_hud
 var sin_solape=true
 for key in ["move","fire","jump"]:
  var at:Vector2=pad.centers[key];var rad:float=pad.radii[key]
  sin_solape=sin_solape and at.x-rad>=pad.seguro-1 and at.x+rad<=pad.size.x-pad.seguro+1 and at.y+rad<=fin
 check(sin_solape,"Controles landscape 19.5:9 fuera de zona notch/HUD")
 pad.press(40,pad.centers.fire,false);pad.layout(Vector2(540,960))
 check(pad.fire_id<0 and not pad.firing_now(),"Giro de pantalla cancela todas las pulsaciones")
 g.queue_free();await process_frame
 print("ARCADE TÁCTIL · ",errores," fallos")
 quit(errores)
func arrastrar_movimiento(pad,m:Vector2):
 arrastra(3,m-Vector2(0,pad.radii.move*.58))
