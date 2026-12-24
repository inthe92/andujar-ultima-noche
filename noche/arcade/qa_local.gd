extends RefCounted
# Canal de diagnóstico local, sólo para la edición macOS Arcade QA.
# Nunca transmite imágenes, registros, credenciales ni datos automáticamente.
const Arms=preload("res://noche/armas.gd")
const RUTA="user://qa_incidentes"
const CONFIG="user://arcade_qa_config.json"
const BUILD="res://noche/arcade/qa_build.json"
const CHAT="https://chatgpt.com/"
const COLOR=Color("#efb66a")
var base_dir=RUTA
var logger:Logger
var previa:Dictionary={}
var foto_previa:Image
var en_curso=false
var ultimo=""
var estado=""
var abrir_destino=true
const MUESTRAS_FRAME=1024
var frames_ms=PackedFloat32Array()
var frame_cursor:=0
var frame_count:=0
var frame_ultimo:=0

func muestrear(jugando:bool,ahora_usec:int):
 if not jugando:
  frame_ultimo=0
  return
 if frames_ms.size()!=MUESTRAS_FRAME:frames_ms.resize(MUESTRAS_FRAME)
 if frame_ultimo<=0:
  frame_cursor=0;frame_count=0;frame_ultimo=ahora_usec
  return
 var ms=(ahora_usec-frame_ultimo)/1000.
 frame_ultimo=ahora_usec
 if ms<=0.:return
 frames_ms[frame_cursor]=ms
 frame_cursor=(frame_cursor+1)%MUESTRAS_FRAME
 frame_count=mini(MUESTRAS_FRAME,frame_count+1)

func resumen_frames()->Dictionary:
 var recientes:Array[float]=[]
 var duracion=0.
 for i in frame_count:
  var ms=float(frames_ms[posmod(frame_cursor-1-i,MUESTRAS_FRAME)])
  recientes.append(snappedf(ms,.01));duracion+=ms
  if duracion>=8000.:break
 recientes.reverse()
 var orden=recientes.duplicate();orden.sort()
 var n=orden.size()
 return {"ventana_ms":snappedf(duracion,.01),"n":n,"ms":recientes,"p50":orden[floori((n-1)*.50)] if n else 0.,"p95":orden[ceili((n-1)*.95)] if n else 0.,"p99":orden[ceili((n-1)*.99)] if n else 0.,"max":orden.back() if n else 0.,"lentos_33ms":recientes.filter(func(v):return v>33.33).size()}


class Conteo extends Logger:
 var mutex=Mutex.new()
 var conteos={"motor":0,"avisos":0,"scripts":0,"shaders":0}
 # Sólo números, no archivos, líneas, mensajes ni trazas: pueden contener
 # nombres y rutas privadas, y el logger se llama también desde hilos.
 func _log_error(_function:String,_file:String,_line:int,_code:String,_rationale:String,_editor_notify:bool,error_type:int,_script_backtraces:Array[ScriptBacktrace])->void:
  var categoria="motor"
  match error_type:
   Logger.ERROR_TYPE_WARNING:categoria="avisos"
   Logger.ERROR_TYPE_SCRIPT:categoria="scripts"
   Logger.ERROR_TYPE_SHADER:categoria="shaders"
  mutex.lock()
  conteos[categoria]+=1
  mutex.unlock()
 func leer()->Dictionary:
  mutex.lock()
  var copia=conteos.duplicate()
  mutex.unlock()
  return copia

static func disponible(opciones:PackedStringArray,es_arcade:bool,mac:bool,deck:bool,feature:bool)->bool:
 return es_arcade and mac and not deck and not "--tactil" in opciones and not "--bot" in opciones and not "--review" in opciones and (feature or "--qa-local" in opciones)

func iniciar():
 if logger!=null:return
 logger=Conteo.new()
 OS.add_logger(logger)
 print("ARCADE QA LOCAL · activo; no transmite datos")

func cerrar():
 if logger!=null:OS.remove_logger(logger)
 logger=null;foto_previa=null;previa.clear()

static func url_chat(config:Dictionary)->String:
 var url=str(config.get("chat_url",CHAT))
 # No permitir protocolos del sistema, ejecución ni destinos externos.
 return url if url=="https://chatgpt.com" or url.begins_with("https://chatgpt.com/") else CHAT

func destino()->String:
 if not FileAccess.file_exists(CONFIG):return CHAT
 var config=JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
 return url_chat(config) if config is Dictionary else CHAT

func info_build()->Dictionary:
 var b={"version":str(ProjectSettings.get_setting("application/config/version","beta-qa")),"revision":"sin_revision"}
 if FileAccess.file_exists(BUILD):
  var datos=JSON.parse_string(FileAccess.get_file_as_string(BUILD))
  if datos is Dictionary:
   b.version=str(datos.get("version",b.version)).left(32)
   b.revision=str(datos.get("revision",b.revision)).left(64)
 return b

func contexto(g,origen:String)->Dictionary:
 var d=g.sim.arcade
 var p:Dictionary=g.sim.players[1]
 var b=info_build()
 var tamanio:Vector2i=g.get_viewport().get_texture().get_size()
 return {
  "version":b.version,"revision":b.revision,"formato":1,
  "fecha_utc":Time.get_datetime_string_from_system(true)+"Z",
  "origen":origen,"estado_juego":g.state,"escena":g.scene_file_path,
  "posicion_mapa":[g.pos.x,g.pos.y,g.pos.z],"yaw":g.yaw,"pitch":g.pitch,
  "ola":d.ronda,"restantes":d.restantes(g.sim),"vivos":d.vivos(g.sim),"pendientes":d.pendientes,
  "segundos_sim":g.sim.timer,"tick":g.sim.tick,"puntos":d.puntuacion,
  "vida":g.hp,"armadura":g.armour,"arma":Arms.ARCADE_NAMES[g.gun] if g.gun>=0 and g.gun<Arms.ARCADE_NAMES.size() else str(g.gun),
  "arma_id":g.gun,"municion_cargada":Arms.loaded(p),"arsenal":p.get("owned",0),
  "iglesia":g.sim.visita_iglesia,"fps":Engine.get_frames_per_second(),
  "resolucion_viewport":[tamanio.x,tamanio.y],"resolucion":[tamanio.x,tamanio.y],"escala_3d":g.get_viewport().scaling_3d_scale,
  "motor":Engine.get_version_info().string,"render":RenderingServer.get_current_rendering_method(),
  "ms_proceso":Performance.get_monitor(Performance.TIME_PROCESS)*1000.,
  "ms_fisica":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.,
  "memoria_mb":OS.get_static_memory_usage()/1048576.,
  "frames_recientes":resumen_frames(),
  "draw_calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
  "primitivas":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
  "texturas_mb":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.,
  "errores_desde_inicio":logger.leer() if logger else {},
  "nota":"Datos del mundo ficticio del juego. No incluye identidad, rutas de usuario, mensajes de error, cuenta ni red."
 }

func foto(g)->Image:
 if DisplayServer.get_name()=="headless":return null
 var imagen=g.get_viewport().get_texture().get_image()
 if imagen==null or imagen.is_empty():return null
 return imagen

func recordar_pausa(g):
 if en_curso or g.state!="play":return
 previa=contexto(g,"ultimo_frame_jugable")
 foto_previa=foto(g)

func olvidar_pausa():
 previa.clear();foto_previa=null

static func identificador()->String:
 return Time.get_datetime_string_from_system(true).replace(":","-").replace("T","_")+"-"+str(Time.get_ticks_usec())

func guardar(datos:Dictionary,imagen:Image)->String:
 var id=identificador()
 var carpeta=base_dir.path_join(id)
 var error=DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(carpeta))
 if error!=OK:return ""
 datos["id"]=id
 datos["captura"]="no_disponible"
 if imagen!=null and not imagen.is_empty():
  if imagen.save_png(carpeta.path_join("captura.png"))==OK:
   datos["captura"]="captura.png"
   datos["resolucion"]=[imagen.get_width(),imagen.get_height()]
 var fichero=FileAccess.open(carpeta.path_join("informe.json"),FileAccess.WRITE)
 if fichero==null:return ""
 fichero.store_string(JSON.stringify(datos,"  "));fichero.close()
 # Puntero atómico: sólo identifica una carpeta relativa propia.
 var tmp=base_dir.path_join("ultimo.tmp")
 var puntero=FileAccess.open(tmp,FileAccess.WRITE)
 if puntero!=null:
  puntero.store_string(JSON.stringify({"id":id,"informe":id+"/informe.json","captura":id+"/captura.png" if datos.captura=="captura.png" else ""}))
  puntero.close()
  DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(base_dir.path_join("ultimo.json")))
 return id

func reportar(g)->bool:
 if en_curso or not g.state in ["play","pause"]:return false
 en_curso=true
 var datos=contexto(g,"captura_jugando") if g.state=="play" else (previa.duplicate(true) if not previa.is_empty() else contexto(g,"pausa_sin_frame_previo"))
 var imagen=foto(g) if g.state=="play" or previa.is_empty() else foto_previa
 if g.state=="play":previa=datos.duplicate(true);foto_previa=imagen
 # Capturar y guardar antes de mostrar la pausa o abrir otra aplicación.
 var id=guardar(datos,imagen)
 if g.state=="play":g.stop("pause")
 if id.is_empty():
  estado="NO SE PUDO GUARDAR"
  en_curso=false;g.hud.queue_redraw()
  return false
 ultimo=id
 estado="INFORME GUARDADO · EXPLÍCASELO A DOT"
 en_curso=false;g.hud.queue_redraw()
 if abrir_destino and DisplayServer.get_name()!="headless":
  DisplayServer.clipboard_set("Andújar Arcade · Incidencia "+id+" · ola "+str(datos.ola)+" · "+str(datos.arma)+". He guardado una captura y datos locales. Te explico qué ocurre:")
  OS.shell_open(destino())
 return true

static func rect_boton(tam:Vector2)->Rect2:
 var ancho=minf(340.,tam.x*.80)
 return Rect2((tam.x-ancho)*.5,tam.y*.845,ancho,42.)

func entrada(g,event:InputEvent)->bool:
 if not g.state in ["play","pause"]:return false
 if event is InputEventKey and event.keycode==KEY_F8:
  if event.pressed and not event.echo:reportar(g)
  return true
 if g.state=="pause" and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and rect_boton(g.hud.size).has_point(event.position):
  if event.pressed:reportar(g)
  return true
 return false

func dibujar(g):
 var w=g.hud.size.x;var h=g.hud.size.y
 if g.state=="play":
  var r=Rect2(w-140.,36.,130.,23.)
  g.hud.draw_rect(r,Color("#241a15d5"))
  g.hud.draw_rect(r,Color("#ab745b"),false,1.)
  g.txt("F8  ·  REPORTAR",r.get_center().x,r.position.y+16.,12,COLOR)
 elif g.state=="pause":
  var r=rect_boton(g.hud.size)
  g.hud.draw_rect(r,Color("#483024"))
  g.hud.draw_rect(r,COLOR,false,2.)
  g.txt("REPORTAR INCIDENCIA · F8",r.get_center().x,r.get_center().y+6.,17,COLOR)
  if not estado.is_empty():g.txt(estado,w*.5,r.end.y+17.,12,COLOR)
