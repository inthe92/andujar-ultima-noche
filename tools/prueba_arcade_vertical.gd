extends SceneTree
# Godot --path . --script res://tools/prueba_arcade_vertical.gd -- --tactil
const Arms=preload("res://noche/armas.gd")
var g
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func toque(id:int,pos:Vector2,pressed=true):
 var e=InputEventScreenTouch.new()
 e.index=id;e.position=pos;e.pressed=pressed
 g._input(e)
func drag(id:int,pos:Vector2):
 var e=InputEventScreenDrag.new();e.index=id;e.position=pos;g._input(e)
func tap(id:int,pos:Vector2):
 toque(id,pos);toque(id,pos,false)
func foto(name:String):
 if DisplayServer.get_name()=="headless":return
 g.update_view();g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-vertical-"+name+".png")
func resize(v:Vector2i):
 root.size=v;await process_frame
 g.fit_window();await process_frame
 g.pad_input.layout(g.hud.size)
func run():
 root.size=Vector2i(486,1053)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame
 await resize(Vector2i(486,1053))
 var pad=g.pad_input
 check(g.arcade_mode and g.touch and pad.size.y/pad.size.x>1.95,"Entrada real táctil en vertical 9:19.5")
 if OS.get_cmdline_user_args()==PackedStringArray(["--tactil"]):check(g.state=="title","Argumento del lanzamiento web muestra aviso al iniciar")
 await foto("aviso")
 tap(1,g.menu_arcade.rectangulo(g,0).get_center())
 check(g.state=="title" and g.menu_arcade.vista=="mapas","Título vertical pide mapa")
 await foto("mapas")
 tap(1,g.menu_arcade.rectangulo(g,0).get_center())
 check(g.state=="play","Título vertical inicia la partida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 p.safe=999.;d.pausa=500.;d.ronda=0
 var m=pad.centers.move;var f=pad.centers.fire
 var aim=Vector2(pad.size.x*.70,pad.size.y*.32)
 var circles=["move","fire","jump"]
 var libre=true
 for n in circles:
  var c:Vector2=pad.centers[n];var r:float=pad.radii[n]
  libre=libre and c.x-r>=pad.seguro-1 and c.x+r<=pad.size.x-pad.seguro+1 and c.y+r<=pad.size.y-pad.limite_hud and c.y-r>pad.limite_cabecera
 for i in circles.size():
  for j in range(i+1,circles.size()):
   libre=libre and pad.centers[circles[i]].distance_to(pad.centers[circles[j]])>pad.radii[circles[i]]+pad.radii[circles[j]]
 check(libre,"Tres círculos grandes, sin solapes o HUD")
 check(pad.buttons.weapon.position.y>=pad.size.y-pad.limite_hud and pad.buttons.reload.size.y>=48. and pad.buttons.weapon.size.y>=48.,"Celdas grandes de arma y recarga inferiores")
 var rostro=Vector2(pad.size.x*.5,pad.size.y-18.)
 check(not pad.buttons.weapon.has_point(rostro) and not pad.buttons.reload.has_point(rostro) and pad.press(90,rostro,false)=="","Retrato central no intercepta arma o munición en vertical")
 toque(3,m);drag(3,m-Vector2(0,pad.radii.move*.62))
 var yaw=g.yaw;var pitch=g.pitch
 toque(4,aim);drag(4,aim+Vector2(28,16));toque(5,f)
 check(pad.move_id==3 and pad.aim_id==4 and pad.fire_id==5 and absf(g.yaw-yaw)>.08 and absf(g.pitch-pitch)>.02,"Tres dedos verticales independientes, cámara por arrastre")
 var at=p.p;var shots=p.shots
 for i in 30:g._physics_process(1./60.)
 check(p.shots>shots and p.p.distance_to(at)>.12,"Movimiento y disparo durante simulación vertical")
 g.reflect();await foto("partida")
 d.pickups.ganar_arma(p,Arms.SHOTGUN);g.reflect();g.next_gun=Arms.SIDEARM
 tap(6,pad.buttons.weapon.get_center())
 check(g.next_gun==Arms.SHOTGUN and pad.fire_id==5 and pad.move_id==3,"Ciclo arma vertical sin liberar otros dedos")
 toque(5,f,false);toque(3,m,false);toque(4,aim,false)
 for i in 30:g._physics_process(1./60.)
 check(p.gun==Arms.SHOTGUN,"Arma cambia en simulación real")
 tap(7,pad.buttons.reload.get_center())
 check(g.reload_pressed,"Recarga por celda vertical")
 g.reload_pressed=false
 g.reflect();await foto("escopeta")
 tap(8,pad.buttons.pause.get_center())
 check(g.state=="pause","Pausa vertical")
 await foto("pausa")
 tap(9,g.menu_arcade.rectangulo(g,0).get_center())
 check(g.state=="play","Continuar en vertical")
 # Rotar durante fuego + movimiento cancela pulsaciones, no cambia estado.
 toque(10,pad.centers.move);drag(10,pad.centers.move+Vector2(0,-25));toque(11,pad.centers.fire)
 var viejo=sim.tick
 await resize(Vector2i(1053,486))
 check(g.sim==sim and g.state=="play" and pad.size.x>pad.size.y and pad.move_id<0 and pad.fire_id<0 and not pad.firing_now(),"Giro a horizontal limpia dedos sin pausar ni reiniciar")
 rostro=Vector2(pad.size.x*.5,pad.size.y-18.)
 check(not pad.buttons.weapon.has_point(rostro) and not pad.buttons.reload.has_point(rostro) and pad.press(91,rostro,false)=="","Retrato central no intercepta arma o munición en horizontal")
 tap(92,pad.buttons.weapon.get_center())
 check(g.next_gun==Arms.SIDEARM,"Tocar placa ARMA horizontal cambia arma")
 tap(93,pad.buttons.reload.get_center())
 check(g.reload_pressed,"Tocar placa MUNICIÓN horizontal recarga")
 g.reload_pressed=false
 for i in 3:g._physics_process(1./60.)
 check(sim.tick>viejo,"La simulación avanza después del giro")
 await foto("horizontal")
 await resize(Vector2i(486,1053))
 check(g.sim==sim and g.state=="play" and pad.size.y>pad.size.x,"Giro inverso conserva partida")
 # Four additional turns with narrow safe areas and changed toolbar.
 for medidas in [Vector2i(1524,786),Vector2i(786,1704),Vector2i(1745,900),Vector2i(900,1950)]:
  await resize(medidas)
  # The OS can clamp a native window to its available desktop. Use the actual size.
  var r=float(root.size.x)/root.size.y
  var canvas_ratio=pad.size.x/pad.size.y
  var view_ratio=g.camera.get_viewport().get_visible_rect().size.aspect()
  check(absf(canvas_ratio/r-1.)<.012 and absf(view_ratio/r-1.)<.012 and g.state=="play" and g.sim==sim,"Relación de aspecto HUD/cámara tras giro "+str(medidas))
 await resize(Vector2i(486,1053))
 toque(12,pad.centers.move);drag(12,pad.centers.move+Vector2(0,-25));toque(13,pad.centers.fire)
 check(pad.move_id==12 and pad.fire_id==13,"Nuevos dedos tras giro aceptados")
 toque(12,pad.centers.move,false);toque(13,pad.centers.fire,false)
 g.state="won";sim.finished=true
 check(not pad.rect_fin(0).intersects(pad.rect_fin(1)),"Victoria vertical: botones apilados sin solape")
 await foto("victoria")
 tap(14,pad.rect_fin(0).get_center())
 check(g.state=="play" and not sim.finished,"Victoria permite infinito vertical")
 g.state="dead";await foto("derrota")
 tap(15,pad.rect_fin(2).get_center())
 check(g.state=="play" and g.sim!=sim and g.sim.players[1].owned==1,"Reinicio vertical vuelve a pistola inicial")
 g.queue_free();await process_frame
 print("ARCADE VERTICAL · ",errores," fallos");quit(errores)
