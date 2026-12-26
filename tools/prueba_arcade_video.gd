extends SceneTree
# Menú VÍDEO del ordenador: sale siempre en PC, con Vulkan o sin él, se guarda y se
# maneja con ratón, teclado y mando. Un portátil táctil no se confunde con un móvil.
const Perfil=preload("res://noche/arcade/perfil_deck.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func idx(id:String)->int:return g.menu_arcade.opciones(g).map(func(a):return a.id).find(id)
func texto(id:String)->String:return g.menu_arcade.opciones(g)[idx(id)].txt
func tap(id:String):g.menu_arcade.puntero(g,g.menu_arcade.rectangulo(g,idx(id)).get_center())
func run():
 root.size=Vector2i(960,540)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.checkpoint_arcade=null;var m=g.menu_arcade;m.persistir=false;g.stop("title");m.reiniciar(g)
 var ruta=OS.get_temp_dir().path_join("andoomjar-video-%d.cfg"%Time.get_ticks_usec());m.prefs_ruta=ruta
 check(not g.touch,"En ordenador no salen los botones del móvil")
 tap("ajustes");check(idx("video")<0,"Sin ordenador delante no hay menú VÍDEO")
 for vulkan in [true,false]:
  var f=Perfil.new();f.configurar_pc(g);f.vulkan=vulkan;f.escalera=f.ESCALERA_PC if vulkan else f.ESCALERA_GL;f.aplicar(g);g.grafica=f;m.persistir=true
  m.reiniciar(g);tap("ajustes");tap("video")
  var filas=m.opciones(g);var pantalla=Rect2(Vector2.ZERO,g.hud.size);var bien=true
  for i in filas.size():
   bien=bien and pantalla.encloses(m.rectangulo(g,i)) and m.rectangulo(g,i).size.y>=30.
   for j in i:bien=bien and not m.rectangulo(g,i).intersects(m.rectangulo(g,j))
  check(m.vista=="video" and bien and filas.map(func(a):return a.id)==["pantalla","ventana","nitidez","efectos","escalado","limite","vsync","volver"],"VÍDEO completo y sin solapes (%s)"%("Vulkan" if vulkan else "OpenGL"))
  g.hud.queue_redraw();await process_frame
  m.seleccionado=idx("nitidez");m.horizontal(g,1);m.horizontal(g,1);m.horizontal(g,1)
  check(f.nitidez==3 and is_equal_approx(f.escala,.77) and is_equal_approx(root.scaling_3d_scale,.77) and texto("nitidez").ends_with("77%"),"Nitidez a mano: "+texto("nitidez"))
  m.seleccionado=idx("limite");m.horizontal(g,1);m.horizontal(g,1)
  check(Engine.max_fps==60 and f.objetivo==60 and texto("limite").ends_with("60"),"Límite de fotogramas: "+texto("limite"))
  tap("vsync");check(not f.vsync and texto("vsync").ends_with("NO"),"Sincronización vertical")
  tap("ventana");check(f.ventana==1 and texto("ventana").ends_with("1280 × 720"),"Tamaño de ventana: "+texto("ventana"))
  tap("pantalla");check(f.completa and not m.opciones(g)[idx("ventana")].activo,"Pantalla completa, con la resolución del monitor")
  var antes:int=f.efectos;tap("efectos")
  check((f.efectos!=antes or antes==5) and m.aviso.is_empty() if vulkan else (f.efectos==antes and m.aviso.contains("controladores")),"Efectos: "+(texto("efectos") if vulkan else m.aviso))
  # Lo elegido vuelve al abrir otra vez.
  var otro=Perfil.new();otro.configurar_pc(g);g.grafica=otro;m.configurar(g,true)
  check(otro.nitidez==3 and otro.limite_pc==2 and not otro.vsync and otro.ventana==1 and otro.completa and Engine.max_fps==60,"Se guarda y se recupera")
  g.grafica=f;tap("ajustes");tap("video");m.retroceder(g);check(m.vista=="ajustes" and m.seleccionado==idx("video"),"Atrás vuelve a Ajustes")
  m.retroceder(g);check(m.vista=="principal","Y de Ajustes al menú");DirAccess.remove_absolute(ruta)
 # Con la nitidez fija el freno no toca nada; en automático, sí.
 var p=Perfil.new();p.pc=true;p.escalera=p.ESCALERA_GL;p.objetivo=60;p.ajuste(20.);p.ajuste(20.);check(p.peldano==2 and is_equal_approx(p.escala,.77),"En OpenGL el freno baja la resolución")
 check(p.caben(Vector2i(1920,1080)).size()==5 and p.caben(Vector2i(800,600))==[0],"Sólo ofrece ventanas que caben")
 # Tocar la pantalla de un portátil saca los botones; el teclado los quita.
 g.touch=true;var e=InputEventKey.new();e.keycode=KEY_W;e.pressed=true;g._input(e);check(not g.touch,"El teclado quita los botones táctiles")
 g.grafica=null;g.queue_free();await process_frame
 print("ARCADE VIDEO · ",errores," fallos");quit(errores)
