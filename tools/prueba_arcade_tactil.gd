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
  toque(99,g.menu_arcade.rectangulo(g,0).get_center());toque(99,g.menu_arcade.rectangulo(g,0).get_center(),false)
 else:g.begin()
 check(g.state=="play","Toque inicia partida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var inventario:Dictionary=g.get_meta("arcade_limpieza",{})
 check(inventario.get("VallaPolicia",0)==28 and inventario.get("VallaJardin",0)==62 and inventario.get("Bolardo",0)==54,"Vallas y bolardos retirados de escena antes del índice")
 check(inventario.get("SillaMisa3D",0)==64 and g.get_node("Centro/PlazaEspana/TerrazaMisaDeSiete").get_child_count()==0,"Zona de mesas despejada")
 check(g.get_node("Centro/VerjaSanMiguel").get_child_count()>0 and sim.level.plataformas_vehiculos.size()==26 and sim.impulsos.pads.size()>=4,"Verja arquitectónica y 26 plataformas útiles conservadas")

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
 # Doble toque en la palanca: esquiva hacia donde empuja; uno solo, no.
 pad.toque_ms=-9999;p.arcade_roll=0.;p.arcade_roll_cd=0.
 toque(31,m);arrastra(31,m+Vector2(60,0));g._physics_process(1./60.);check(p.arcade_roll<=0.,"Mover la palanca no esquiva")
 toque(31,m,false);toque(32,m);arrastra(32,m+Vector2(60,0));g._physics_process(1./60.)
 var derecha=Vector3(cos(p.dir.x),0,sin(p.dir.x))
 check(p.arcade_roll>0. and p.arcade_roll_dir.dot(derecha)>.9,"Doble toque en la palanca esquiva hacia ese lado")
 toque(32,m,false);for i in 60:g._physics_process(1./60.)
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
 check(g.reload_pressed,"Recarga mediante celda MUNICIÓN inferior")
 g.reload_pressed=false
 p.mag=0;p.stage_r=Arms.IDLE;p.queued=false;g.reflect()
 for i in 120:g._physics_process(1./60.)
 check(p.mag>0,"Recarga automática al agotar cargador, con tiempo de simulación")
 # Tocar ARMA cambia directamente a la siguiente disponible sin
 # liberar los demás dedos ni detener la simulación.
 boton(18,"weapon")
 check(g.next_gun==Arms.SIDEARM,"Con solo pistola, ARMA no elige bloqueadas")
 d.pickups.ganar_arma(p,Arms.SHOTGUN);g.reflect();g.next_gun=Arms.SIDEARM
 toque(3,m);arrastrar_movimiento(pad,m)
 toque(7,aimed);toque(12,f)
 boton(19,"weapon")
 check(g.next_gun==Arms.SHOTGUN and pad.move_id==3 and pad.fire_id==12 and pad.aim_id==7,"ARMA selecciona escopeta sin soltar otros dedos")
 for i in 28:g._physics_process(1./60.)
 check(p.gun==Arms.SHOTGUN and g.state=="play","Cambio real durante la partida")
 boton(20,"weapon")
 check(g.next_gun==Arms.SIDEARM,"Salta las bloqueadas y vuelve a pistola")
 d.pickups.ganar_arma(p,Arms.BRUSH);g.reflect();g.next_gun=Arms.SIDEARM
 boton(21,"weapon");boton(22,"weapon")
 check(g.next_gun==2,"Dos toques consecutivos avanzan hasta motosierra")
 toque(3,m,false);toque(7,aimed,false);toque(12,f,false,true)
 check(not pad.buttons.has("close_arsenal"),"No existe selector ni botón de cerrar")
 await foto("cambio-directo")
 check(not pad.buttons.has("extra") and not pad.buttons.has("kick") and pad.buttons.weapon.position.y>=pad.size.y-pad.limite_hud and pad.buttons.reload.position.y>=pad.size.y-pad.limite_hud,"Sin acciones extra ni botones flotantes de arma/recarga")
 g.acciones_pulsadas.clear()
 check(not pad.buttons.has("interact") and d.zonas.final_abierto(),"No hay botón ABRIR ni accesos en móvil")
 # Las bajas no paran los controles ni abren un menú de nivel.
 var previo=sim.tick
 for i in 30:d.baja(p,{"k":0,"p":p.p})
 g._physics_process(1./60.)
 check(sim.tick>previo and g.state=="play","Las bajas no abren menús ni detienen gameplay")
 check(d.puntos.size()>1850,"Toda la ciudad disponible en móvil")
 toque(30,pad.centers.move);arrastra(30,pad.centers.move-Vector2(0,30))
 boton(31,"pause")
 check(g.state=="pause" and pad.move_id<0 and pad.stick==Vector2.ZERO,"Pausa libera todos los controles")
 var continuar=g.menu_arcade.rectangulo(g,0).get_center();toque(32,continuar);toque(32,continuar,false)
 check(g.state=="play","Pausa regresa con toque directo")
 toque(33,pad.centers.fire);g.lost_focus()
 check(g.state=="pause" and pad.fire_id<0 and not pad.firing_now(),"Perder foco pausa y limpia fuego")
 toque(34,g.menu_arcade.rectangulo(g,0).get_center());toque(34,g.menu_arcade.rectangulo(g,0).get_center(),false)
 g.state="won";sim.finished=true
 var infinito=pad.rect_fin(0).get_center()
 toque(35,infinito);toque(35,infinito,false)
 check(g.state=="play" and not sim.finished,"Victoria permite modo infinito con toque")
 g.state="dead"
 var otra=g.checkpoint_rect(0).get_center()
 toque(36,otra);toque(36,otra,false)
 check(g.state=="play" and g.sim.arcade.zonas.final_abierto(),"Fin de partida permite volver a jugar con toque")
 # Las acciones retiradas del táctil siguen accesibles en PC y mando.
 g.touch=false;g.acciones_pulsadas.clear()
 var tecla=InputEventKey.new();tecla.keycode=KEY_Q;tecla.pressed=true
 g._input(tecla)
 check(g.acciones_pulsadas.get("kick",false),"Teclado conserva patada")
 g.acciones_pulsadas.clear()
 var mando=InputEventJoypadButton.new();mando.button_index=JOY_BUTTON_DPAD_UP;mando.pressed=true
 g._input(mando)
 check(g.acciones_pulsadas.get("grenade",false),"Mando conserva petardo")
 g.acciones_pulsadas.clear();g.touch=true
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
 # Presupuesto móvil bajo una ráfaga de efectos decorativos; las muertes
 # animadas tienen su propio lote, por lo que nunca se recortan aquí.
 var car=g.carnage
 check(car.movil_ligero,"Presupuesto gráfico móvil separado de PC")
 for i in 200:
  var e={"id":20000+i,"k":0,"life":0,"death":0,"flash":.1,"cut":false,"arcade_muerte_registrada":true}
  car.impact(g,e,g.pos+Vector3((i%10)*.2,0,int(i/10)*.2))
 check(car.pieces.size()<=24 and car.remains.size()<=20,"24 partículas y 20 marcas como máximo tras 200 bajas")
 g.queue_free();await process_frame
 print("ARCADE TÁCTIL · ",errores," fallos")
 quit(errores)
func arrastrar_movimiento(pad,m:Vector2):
 arrastra(3,m-Vector2(0,pad.radii.move*.58))
