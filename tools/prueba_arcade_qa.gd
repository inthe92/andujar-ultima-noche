extends SceneTree
const QA=preload("res://noche/arcade/qa_local.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func tecla(g,codigo:int,pulsada:bool=true,eco:bool=false):
 var ev=InputEventKey.new();ev.keycode=codigo;ev.pressed=pulsada;ev.echo=eco
 g._input(ev)
func run():
 check(QA.disponible(PackedStringArray(["--qa-local"]),true,true,false,false),"Perfil QA explícito macOS Arcade")
 check(QA.disponible(PackedStringArray(),true,true,false,true),"Feature exportada activa QA")
 check(not QA.disponible(PackedStringArray(),true,false,false,true) and not QA.disponible(PackedStringArray(),false,true,false,true) and not QA.disponible(PackedStringArray(),true,true,true,true) and not QA.disponible(PackedStringArray(["--tactil"]),true,true,false,true),"Web, Historia, Deck y táctil no activan QA")
 check(QA.url_chat({"chat_url":"https://chatgpt.com/dots?id=local"})=="https://chatgpt.com/dots?id=local" and QA.url_chat({"chat_url":"https://otro.example"})==QA.CHAT and QA.url_chat({"chat_url":"https://chatgpt.com.ejemplo.net"})==QA.CHAT,"Destino configurable sólo HTTPS ChatGPT")
 if not OS.has_feature("macos"):
  print("ARCADE QA MAC · ",errores," fallos · prueba de contexto requiere Mac");quit(errores);return
 root.size=Vector2i(1280,800)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.muted=true;g.set_process(false);g.set_physics_process(false)
 await process_frame;g.begin()
 var qa=g.qa_local
 check(qa!=null and qa.logger!=null,"Instancia y contador de errores activos en el juego")
 qa.abrir_destino=false
 qa.base_dir="/tmp/andujar-qa-prueba-"+str(Time.get_ticks_usec())
 var avisos_antes=qa.logger.leer().avisos
 push_warning("Prueba QA · contador de aviso sin guardar mensaje")
 check(qa.logger.leer().avisos>=avisos_antes+1,"Logger cuenta avisos sin almacenar mensajes")
 if DisplayServer.get_name()!="headless":
  g.hud.queue_redraw()
  for i in 6:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-qa-antes.png")
 var muestra=1000000
 qa.muestrear(false,muestra)
 qa.muestrear(true,muestra)
 for i in range(120):
  muestra+=35000 if i==60 else 8300
  qa.muestrear(true,muestra)
 var lat=qa.resumen_frames()
 check(lat.n==120 and lat.max==35. and lat.lentos_33ms==1 and lat.p95<9.,"Historial de frames detecta un tirón y conserva percentiles")
 var p_original:Vector3=g.pos
 var ola=int(g.sim.arcade.ronda)
 tecla(g,KEY_F8)
 check(g.state=="pause" and not qa.ultimo.is_empty(),"F8 guarda incidencia y pausa sin disparar")
 var carpeta=qa.base_dir.path_join(qa.ultimo)
 var datos=JSON.parse_string(FileAccess.get_file_as_string(carpeta.path_join("informe.json")))
 var puntero=JSON.parse_string(FileAccess.get_file_as_string(qa.base_dir.path_join("ultimo.json")))
 check(datos.id==qa.ultimo and puntero.id==qa.ultimo and puntero.informe==qa.ultimo+"/informe.json","JSON y puntero relativo de último informe")
 check(qa.previa.estado_juego=="play" and datos.estado_juego=="play" and datos.origen=="captura_jugando" and datos.ola==ola and is_equal_approx(datos.posicion_mapa[0],p_original.x),"Contexto del instante previo a pausa")
 check(datos.frames_recientes.n==120 and datos.frames_recientes.max==35. and datos.has("draw_calls") and datos.has("texturas_mb"),"F8 incluye historial y carga gráfica antes de pausar")
 check(datos.has("yaw") and datos.has("arma") and datos.has("fps") and datos.has("errores_desde_inicio") and not datos.errores_desde_inicio.has("mensaje"),"Datos mínimos sin logs ni trazas privadas")
 if DisplayServer.get_name()!="headless":
  var imagen=Image.load_from_file(carpeta.path_join("captura.png"))
  check(datos.captura=="captura.png" and imagen.get_width()==datos.resolucion[0] and imagen.get_height()==datos.resolucion[1],"PNG real de juego, dimensiones verificadas")
  g.hud.queue_redraw()
  for i in 4:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-qa-pausa.png")
 else:check(datos.captura=="no_disponible","En headless declara ausencia de PNG, no inventa captura")
 var anterior=qa.ultimo
 tecla(g,KEY_F8,true,true)
 check(qa.ultimo==anterior,"Repetición de tecla no duplica informe")
 g.begin()
 if DisplayServer.get_name()!="headless":
  g.hud.queue_redraw()
  for i in 4:await RenderingServer.frame_post_draw
 g.stop("pause")
 check(not qa.previa.is_empty() and qa.previa.estado_juego=="play","Pausa memoriza sólo último frame jugable")
 var clic=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.pressed=true;clic.position=QA.rect_boton(g.hud.size).get_center()
 g._input(clic)
 check(g.state=="pause" and qa.ultimo!=anterior,"Clic en botón de pausa genera informe sin reanudar")
 var segundo=JSON.parse_string(FileAccess.get_file_as_string(qa.base_dir.path_join(qa.ultimo).path_join("informe.json")))
 check(segundo.origen=="ultimo_frame_jugable" and segundo.estado_juego=="play","Botón usa contexto y captura de antes de pausa")
 g.queue_free();await process_frame
 check(qa.logger==null,"Liberación correcta del logger")
 print("QA LOCAL DE PRUEBA · ",qa.base_dir)
 print("ARCADE QA MAC · ",errores," fallos");quit(errores)
