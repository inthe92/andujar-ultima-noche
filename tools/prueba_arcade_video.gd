extends SceneTree
# Ajustes del ordenador: salen siempre en PC, con Vulkan o sin él, se guardan y se
# manejan con ratón, teclado y mando. Un portátil táctil no se confunde con un móvil.
const Perfil=preload("res://noche/arcade/perfil_deck.gd")
const Pc=preload("res://noche/arcade/ajustes_pc.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func idx(id:String)->int:return g.menu_arcade.opciones(g).map(func(a):return a.id).find(id)
func texto(id:String)->String:return g.menu_arcade.opciones(g)[idx(id)].txt
func tap(id:String):g.menu_arcade.puntero(g,g.menu_arcade.rectangulo(g,idx(id)).get_center())
func ids()->Array:return g.menu_arcade.opciones(g).map(func(a):return a.id)
func aire()->Environment:return g.camera.environment if g.camera.environment else g.camera.get_world_3d().environment
func pulsa(k:int,abajo:=true)->InputEventKey:var e=InputEventKey.new();e.keycode=k;e.pressed=abajo;return e
func boton(b:int,abajo:=true)->InputEventMouseButton:var e=InputEventMouseButton.new();e.button_index=b;e.pressed=abajo;return e
func fila(nombre:String)->int:
 var o=g.menu_arcade.opciones(g)
 for i in o.size():
  if o[i].txt.begins_with(nombre+" · "):return i
 return -1
func teclas(m):
 var t=m.pc.teclas;g.touch=false
 m.reiniciar(g);tap("ajustes");tap("controles_pc");tap("teclas_pc");check(ids().size()==Pc.Teclas.ACCIONES.size()+2,"Una fila por acción")
 m.activar(g,fila("PATADA"));g._input(pulsa(KEY_V));check(t.de[KEY_Q]==KEY_V and m.pc.esperando<0 and m.vista=="teclas_pc","Cambiar una tecla: "+m.opciones(g)[fila("PATADA")].txt)
 m.activar(g,fila("GRANADA"));g._input(boton(MOUSE_BUTTON_XBUTTON1));check(m.opciones(g)[fila("GRANADA")].txt.ends_with("RATÓN 4"),"También los botones del ratón")
 m.activar(g,fila("BOMBA"));g._input(pulsa(KEY_W));check(t.de[KEY_B]==KEY_W and t.de[KEY_W]==KEY_B,"Si ya estaba cogida, se cambian el sitio")
 m.activar(g,fila("SALTAR"));g._input(pulsa(KEY_P));check(m.pc.esperando>=0 and not m.aviso.is_empty(),"Las reservadas no se dejan coger");g._input(pulsa(KEY_ESCAPE));check(m.pc.esperando<0 and t.de[KEY_SPACE]==KEY_SPACE and m.vista=="teclas_pc","Escape cancela sin salir")
 # Jugando: cada tecla nueva hace lo suyo y la vieja ya no.
 g.state="play";g.acciones_pulsadas.clear()
 g._input(pulsa(KEY_V));check(g.acciones_pulsadas.get("kick",false) and not g.acciones_pulsadas.has("shield"),"La tecla nueva da la patada")
 g.acciones_pulsadas.clear();g._input(pulsa(KEY_Q));check(g.acciones_pulsadas.is_empty(),"La de antes ya no hace nada")
 g._input(boton(MOUSE_BUTTON_XBUTTON1));check(g.acciones_pulsadas.get("grenade",false),"Granada con el botón del ratón")
 g.acciones_pulsadas.clear();check(g.rotulo_tecla(KEY_Q)=="V","Los avisos en pantalla dicen la tecla elegida")
 t.agachar_fijo=true;t.traducir(pulsa(KEY_CTRL));check(t.agacharse(),"Agacharse alternando");t.traducir(pulsa(KEY_CTRL,false));check(t.agacharse(),"Soltar no levanta");t.traducir(pulsa(KEY_CTRL));check(not t.agacharse(),"Otra pulsación, de pie")
 t.apuntar_fijo=true;t.traducir(boton(MOUSE_BUTTON_RIGHT));t.traducir(boton(MOUSE_BUTTON_RIGHT,false));check(t.apuntar(),"Apuntar alternando");t.correr_siempre=true;check(t.correr(),"Correr siempre");t.soltar()
 g.state="title";m.guardar_prefs(g);var c=ConfigFile.new();c.load(m.prefs_ruta);var u=Pc.Teclas.new();u.leer(c)
 check(u.de==t.de and u.agachar_fijo and u.correr_siempre,"Las teclas se guardan")
 c.set_value("teclas","PATADA",KEY_A);u.leer(c);check(not u.cambiadas(),"Un archivo estropeado vuelve a las de fábrica")
 m.reiniciar(g);tap("ajustes");tap("controles_pc");tap("teclas_pc");tap("teclas_fabrica");check(not t.cambiadas(),"Restaurar las teclas")
func run():
 root.size=Vector2i(960,540)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.checkpoint_arcade=null;var m=g.menu_arcade;m.persistir=false;g.stop("title");m.reiniciar(g)
 var ruta=OS.get_temp_dir().path_join("andoomjar-video-%d.cfg"%Time.get_ticks_usec());m.prefs_ruta=ruta
 check(not g.touch,"En ordenador no salen los botones del móvil")
 tap("ajustes");check(idx("pantalla_pc")<0 and idx("graficos_pc")<0 and m.pc==null,"Fuera del ordenador, los ajustes de siempre")
 for vulkan in [true,false]:
  var f=Perfil.new();f.configurar_pc(g);f.vulkan=vulkan;f.escalera=f.ESCALERA_PC if vulkan else f.ESCALERA_GL;f.aplicar(g);g.grafica=f;m.configurar(g,true)
  f.completa=false;var tipo="Vulkan" if vulkan else "OpenGL"
  for v in Pc.TITULOS.keys()+["ajustes"]:
   for forma in [Vector2i(960,540),Vector2i(1280,800),Vector2i(640,900)]:
    root.size=forma;await process_frame
    m.vista=v;var filas=m.opciones(g);var pantalla=Rect2(Vector2.ZERO,g.hud.size);var bien=filas[-1].id=="volver"
    for i in filas.size():
     bien=bien and pantalla.encloses(m.rectangulo(g,i)) and m.rectangulo(g,i).size.y>=24.
     for j in i:bien=bien and not m.rectangulo(g,i).intersects(m.rectangulo(g,j))
    if not bien:check(false,"%s cabe en %s (%s)"%[v,forma,tipo])
    g.hud.queue_redraw();await process_frame
  root.size=Vector2i(960,540);await process_frame
  m.reiniciar(g);tap("ajustes");check(ids()==["pantalla_pc","graficos_pc","sonido_pc","controles_pc","juego_pc","idioma","volver"],"Ajustes por secciones (%s)"%tipo)
  tap("pantalla_pc");m.seleccionado=idx("nitidez");m.horizontal(g,1);m.horizontal(g,1);m.horizontal(g,1)
  check(f.nitidez==3 and is_equal_approx(f.escala,.77) and is_equal_approx(root.scaling_3d_scale,.77) and texto("nitidez").ends_with("77%"),"Nitidez a mano: "+texto("nitidez"))
  m.seleccionado=idx("limite");m.horizontal(g,1);m.horizontal(g,1)
  check(Engine.max_fps==60 and f.objetivo==60 and texto("limite").ends_with("60"),"Límite de fotogramas: "+texto("limite"))
  tap("vsync");check(not f.vsync and texto("vsync").ends_with("NO"),"Sincronización vertical")
  tap("ventana");check(f.ventana==1 and texto("ventana").ends_with("1280 × 720"),"Tamaño de ventana: "+texto("ventana"))
  tap("pantalla");check(f.completa and not m.opciones(g)[idx("ventana")].activo,"Pantalla completa, con la resolución del monitor")
  tap("brillo");check(f.brillo==4 and is_equal_approx(aire().adjustment_brightness,float(aire().get_meta("brillo_base"))*1.1),"Brillo: "+texto("brillo"))
  check(is_equal_approx(g.campo_vision(),68.),"De fábrica se ve lo mismo que siempre");tap("campo");check(f.campo==3 and g.campo_vision()>74. and g.campo_vision()<80.,"Campo de visión: "+texto("campo"))
  check(idx("dlss")<0 and idx("reflex")<0,"Sin complemento de NVIDIA no se ofrece DLSS ni Reflex")
  m.retroceder(g);check(m.vista=="ajustes" and m.seleccionado==idx("pantalla_pc"),"Atrás vuelve a Ajustes");tap("graficos_pc")
  if vulkan:
   check(texto("calidad").ends_with("ULTRA") and f.rayos==0,"De fábrica, ULTRA y los rayos sin encender")
   f.poner_calidad(0);check(texto("calidad").ends_with("BAJA") and f.niebla==0 and not f.fuego and f.efectos==1,"Calidad BAJA lo quita todo")
   tap("niebla");check(texto("calidad").ends_with("A MEDIDA") and f.niebla==1,"Tocar algo suelto deja la calidad a medida")
   f.poner_calidad(3);f.escalado=0
   for b in f.BORDES.size():
    f.bordes=b;f.aplicar(g)
    check([root.screen_space_aa,root.use_taa,root.msaa_3d]==[[0,false,0],[1,false,0],[2,false,0],[0,true,0],[0,false,2]][b],"Bordes: "+f.BORDES[b])
   f.escalado=1;f.aplicar(g);check(not root.use_taa and root.msaa_3d==0 and not m.opciones(g)[idx("bordes")].activo,"Con FSR 2 no se suaviza dos veces")
   tap("filtrado");check(f.filtrado==0 and root.anisotropic_filtering_level==0,"Filtro de texturas");f.filtrado=3
  else:
   for id in ["calidad","efectos","rayos","niebla","fuego","brillos"]:
    m.aviso="";tap(id);if not m.aviso.contains("controladores"):check(false,"En OpenGL %s explica qué falta"%id)
   check(m.aviso.contains("controladores"),"En OpenGL dice qué falta: "+m.aviso);f.filtrado=3
  m.retroceder(g);tap("sonido_pc");m.seleccionado=idx("musica");m.horizontal(g,-1);m.horizontal(g,-1)
  check(m.pc.musica==8 and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("ArcadeMusica"))<-1.5 and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("ArcadeFX")),-8.),"La música baja sola, sin tocar los efectos")
  tap("callar");check(not m.pc.callar,"Silencio en segundo plano, a elegir")
  # Lo elegido vuelve al abrir otra vez.
  var otro=Perfil.new();otro.configurar_pc(g);g.grafica=otro;m.pc=null;m.configurar(g,true)
  check(otro.nitidez==3 and otro.limite_pc==2 and not otro.vsync and otro.ventana==1 and otro.completa and otro.brillo==4 and otro.campo==3 and Engine.max_fps==60 and m.pc.musica==8 and not m.pc.callar,"Se guarda y se recupera")
  m.reiniciar(g);tap("ajustes");tap("juego_pc");tap("fabrica");check(otro.nitidez==0 and otro.campo==2 and otro.vsync and m.pc.musica==10 and m.pc.callar,"Restaurar deja todo como de fábrica")
  g.grafica=f;m.reiniciar(g);DirAccess.remove_absolute(ruta)
 teclas(m);DirAccess.remove_absolute(ruta)
 # Con la nitidez fija el freno no toca nada; en automático, sí.
 var p=Perfil.new();p.pc=true;p.escalera=p.ESCALERA_GL;p.objetivo=60;p.ajuste(20.);p.ajuste(20.);check(p.peldano==2 and is_equal_approx(p.escala,.77),"En OpenGL el freno baja la resolución")
 check(p.caben(Vector2i(1920,1080)).size()==5 and p.caben(Vector2i(800,600))==[0],"Sólo ofrece ventanas que caben")
 # Tocar la pantalla de un portátil saca los botones; el teclado los quita.
 g.touch=true;var e=InputEventKey.new();e.keycode=KEY_W;e.pressed=true;g._input(e);check(not g.touch,"El teclado quita los botones táctiles")
 g.grafica=null;g.queue_free();await process_frame
 print("ARCADE VIDEO · ",errores," fallos");quit(errores)
