extends SceneTree
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
var g
var errores=0
func _initialize():run.call_deferred()
func check(v:bool,msg:String):
 print("OK " if v else "FALLO ",msg)
 if not v:errores+=1
func tap(i:int):
 var p=g.menu_arcade.rectangulo(g,i).get_center()
 var e=InputEventScreenTouch.new();e.index=1;e.position=p;e.pressed=true;g._input(e);e.pressed=false;g._input(e)
func key(k):
 var e=InputEventKey.new();e.keycode=k;e.pressed=true;g._input(e)
func mando(k):
 var e=InputEventJoypadButton.new();e.button_index=k;e.pressed=true;g._input(e)
func idx(id:String)->int:return g.menu_arcade.opciones(g).map(func(a):return a.id).find(id)
func foto(label:String):
 if DisplayServer.get_name()=="headless":return
 g.hud.queue_redraw()
 for i in 4:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/andoomjar-menu-"+label+".png")
func resize(tam:Vector2i):
 root.size=tam;await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
func layout_ok()->bool:
 var n=g.menu_arcade.opciones(g).size()
 for i in n:
  var a=g.menu_arcade.rectangulo(g,i)
  if not Rect2(Vector2.ZERO,g.hud.size).encloses(a):return false
  for j in i:
   if a.intersects(g.menu_arcade.rectangulo(g,j)):return false
 return true
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 var ruta=OS.get_temp_dir().path_join("andoomjar-menu-qa-"+str(Time.get_ticks_usec()))
 g.checkpoint_arcade=Checkpoint.new(ruta);g.menu_arcade.persistir=false;g.stop("title")
 check(idx("continuar_guardado")==1 and not g.menu_arcade.opciones(g)[1].activo,"Continuar sin guardado visible e inactivo")
 tap(1);check(g.state=="title","Continuar deshabilitado no arranca")
 for res in [Vector2i(1053,486),Vector2i(486,1053),Vector2i(1280,800)]:
  await resize(res);check(layout_ok(),"Menú título sin solapes "+str(res))
  await foto("titulo-"+str(res.x))
 tap(idx("ajustes"));check(g.menu_arcade.vista=="ajustes","Ajustes desde título")
 var viejo=g.menu_arcade.volumen
 var r=g.menu_arcade.rectangulo(g,idx("vol"));g.menu_arcade.puntero(g,r.position+r.size*Vector2(.23,.5))
 check(g.menu_arcade.volumen==viejo-1 and AudioServer.get_bus_volume_db(0)<0.,"Volumen modifica bus de audio")
 var old=g.pad_input.sensitivity[0]
 g.pad_input.sensitivity[0]=2;tap(idx("h"));check(g.pad_input.sensitivity[0]==3,"Sensibilidad cambia el control real")
 var inv=g.pad_input.invert;tap(idx("invert"));check(g.pad_input.invert!=inv,"Invertir eje funcional")
 var asistencia=g.pad_input.ayuda_apuntado;tap(idx("assist"));check(g.pad_input.ayuda_apuntado!=asistencia,"Ayuda táctil funcional")
 var pref_ruta=ruta+".cfg";g.menu_arcade.persistir=true;g.menu_arcade.prefs_ruta=pref_ruta
 var guardado_h=g.pad_input.sensitivity[0];var guardado_inv=g.pad_input.invert;var guardado_ayuda=g.pad_input.ayuda_apuntado
 var guardado_vol=g.menu_arcade.volumen
 g.menu_arcade.guardar_prefs(g)
 g.pad_input.sensitivity[0]=0;g.pad_input.invert=not guardado_inv;g.pad_input.ayuda_apuntado=not guardado_ayuda;g.menu_arcade.volumen=1
 g.menu_arcade.configurar(g,true)
 check(g.pad_input.sensitivity[0]==guardado_h and g.pad_input.invert==guardado_inv and g.pad_input.ayuda_apuntado==guardado_ayuda and g.menu_arcade.volumen==guardado_vol,"Preferencias Arcade se recargan desde perfil independiente")
 g.menu_arcade.persistir=false;DirAccess.remove_absolute(pref_ruta);tap(idx("ajustes"))
 for res in [Vector2i(1053,486),Vector2i(486,1053),Vector2i(1280,800)]:
  await resize(res);check(layout_ok(),"Ajustes sin solapes "+str(res));await foto("ajustes-"+str(res.x))
 tap(idx("volver"));check(g.state=="title" and g.menu_arcade.vista=="principal","Volver de ajustes conserva título")
 tap(idx("nueva"));check(g.menu_arcade.vista=="mapas" and g.state=="title","Nueva partida pide mapa");tap(0);check(g.state=="play" and g.mapa=="plaza","Nueva partida sin punto")
 g.stop("pause");tap(idx("guardar"));check(not g.checkpoint_disponible() and g.menu_arcade.aviso.contains("Termina"),"Guardar durante combate no inventa punto")
 var d=g.sim.arcade;var p=g.sim.players[1];p.hp=64
 d.ronda=1;d.superadas=0;d.pausa=0.;d.pendientes=0;d.jefe_derrotado=true;g.sim.enemies.clear();d.tras_tick(g.sim)
 tap(idx("guardar"));check(g.checkpoint_disponible() and FileAccess.file_exists(ruta),"Guardar en descanso conserva estado")
 tap(idx("ajustes"));key(KEY_ESCAPE);check(g.menu_arcade.vista=="principal" and g.state=="pause","Escape vuelve a pausa")
 mando(JOY_BUTTON_A);check(g.state=="play","Mando A reanuda pausa")
 g.stop("pause");tap(idx("salir_menu"));check(g.menu_arcade.vista=="confirmar","Salir al menú solicita confirmación")
 tap(idx("no"));check(g.state=="pause","Cancelar mantiene partida")
 tap(idx("salir_menu"));tap(idx("si"));check(g.state=="title" and g.checkpoint_disponible(),"Salir confirmado preserva punto y vuelve a título")
 tap(idx("nueva"));tap(0);check(g.menu_arcade.vista=="confirmar","Nueva partida protegida si hay guardado")
 tap(idx("no"));check(g.checkpoint_disponible() and g.state=="title","Cancelar conserva guardado")
 tap(idx("continuar_guardado"));check(g.state=="play" and g.sim.players[1].hp==64 and g.sim.arcade.superadas==1,"Continuar restaura punto real")
 g.stop("pause");tap(idx("salir_menu"));tap(idx("si"));tap(idx("nueva"));tap(0);tap(idx("si"));check(g.state=="play" and not FileAccess.file_exists(ruta) and g.sim.arcade.ronda==0,"Nueva confirmada borra punto")
 g.pad_input.sensitivity[0]=old;g.pad_input.invert=inv;g.pad_input.ayuda_apuntado=asistencia
 g.queue_free();await process_frame
 print("ARCADE MENU · ",errores," fallos");quit(errores)
