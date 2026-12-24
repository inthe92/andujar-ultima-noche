extends SceneTree
# --headless --path . --script res://tools/prueba_arcade_records_integracion.gd -- --centro --arcade --tactil --solo
const Records=preload("res://noche/arcade/records.gd")
var g
var fallos:=0

func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:fallos+=1

func tap(at:Vector2):
 var e=InputEventScreenTouch.new()
 e.index=1;e.position=at;e.pressed=true;g._input(e)
 e.pressed=false;g._input(e)

func foto(label:String):
 if DisplayServer.get_name()=="headless":return
 g.hud.queue_redraw()
 for i in 4:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_temp_dir().path_join("arcade-records-"+label+".png"))

func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 var base=OS.get_temp_dir().path_join("andujar-registros-integracion-"+str(Time.get_ticks_usec())+".json")
 g.arcade_hud.records=Records.new(base,base+".viejo")
 var r=g.arcade_hud.records
 if g.state=="title":tap(g.menu_arcade.rectangulo(g,0).get_center())
 else:g.begin()
 check(g.state=="play" and g.arcade_mode and g.touch,"Entrada real Arcade táctil")
 var sim=g.sim;var d=sim.arcade
 d.puntuacion=29999;d.ronda=20;d.superadas=20;d.mejor_combo=140;d.victoria=true;sim.finished=true;sim.timer=1200.33
 g.reflect()
 check(g.state=="won" and r.datos.puntos==29999 and r.datos.racha==140 and r.datos.victoria_ms==1200330,"Victoria real registra tiempo antes de continuar")
 for res in [Vector2i(1053,486),Vector2i(486,1053)]:
  root.size=res;await process_frame
  g.fit_window();await process_frame;g.pad_input.layout(g.hud.size)
  var pad=g.pad_input
  check(not pad.rect_fin(0).intersects(pad.rect_fin(1)) and pad.rect_fin(0).position.y>g.hud.size.y*.676,"Resumen y botones no se pisan "+str(res))
  await foto("victoria-"+str(res.x))
 tap(g.pad_input.rect_fin(0).get_center())
 check(g.state=="play" and not sim.finished,"Botón MODO INFINITO sigue funcionando")
 d.ronda=25;d.puntuacion=60000;d.mejor_combo=210;sim.timer=1550.;sim.players[1].hp=0
 g.reflect()
 check(g.state=="dead" and r.datos.oleada==25 and r.datos.puntos==60000 and r.datos.victoria_ms==1200330,"Derrota tras infinito respeta tiempo anterior")
 await foto("derrota-vertical")
 tap(g.pad_input.rect_fin(2).get_center())
 check(g.state=="play" and g.sim!=sim and r.nuevos.is_empty() and r.datos.puntos==60000,"Otra ronda limpia anuncio y mantiene récord")
 check(Records.new(base,base+".viejo").datos==r.datos,"Récords guardados en disco")
 DirAccess.remove_absolute(base)
 g.queue_free();await process_frame
 print("ARCADE RECORDS INTEGRACION · ",fallos," fallos");quit(fallos)
