extends Node
## Busca una versión nueva en las publicaciones de GitHub, la baja por trozos y la
## deja lista para el siguiente arranque. Sólo pide archivos: no envía nada.
const SITIO="https://github.com/inthe92/andujar-ultima-noche/releases/"
const TROZO=4*1024*1024
const MODOS=["SOLA","AVISAR","NUNCA"]
enum {NADA,MIRANDO,HAY,BAJANDO,LISTA,PAGINA}
var g
var carga
var sitio:=SITIO
var estado:=NADA
var modo:=0
var nueva:={} # numero, nombre, motor
var paquete:={} # url, bytes, sha256
var bajado:=0
var fallos:=0
var pedido:HTTPRequest
var parte:=""
var tarea:=-1
var bien:=false
var revisando:=false # ya está entero: se comprueba antes de darlo por bueno
var espera:=0.

static func plataforma()->String:
 if OS.has_feature("arcade_deck"):return "deck"
 if OS.has_feature("arcade_pc"):return "pc"
 return "android" if OS.has_feature("android") else ""
static func sirve()->bool:return OS.has_feature("template") and plataforma()!=""

func preparar(juego,c):
 g=juego;carga=c;process_mode=Node.PROCESS_MODE_ALWAYS
 modo=1 if movil() else 0 # en el móvil no se gastan datos sin preguntar
 # Sólo para las pruebas: un servidor de este mismo equipo.
 for a in OS.get_cmdline_user_args():
  if a.begins_with("--actualizar-de=http://127.0.0.1:"):sitio=a.get_slice("=",1)
func movil()->bool:return OS.has_feature("mobile")
func empezar():
 carga.confirmar()
 if modo!=2 and estado==NADA:mirar()

func pedir(url:String,cabeceras:PackedStringArray,tope:int,listo:Callable):
 soltar()
 pedido=HTTPRequest.new();pedido.use_threads=true;pedido.timeout=60.;pedido.body_size_limit=tope;add_child(pedido)
 pedido.request_completed.connect(listo)
 if pedido.request(url,cabeceras)!=OK:listo.call(HTTPRequest.RESULT_CANT_CONNECT,0,PackedStringArray(),PackedByteArray())
func soltar():
 if is_instance_valid(pedido):pedido.queue_free()
 pedido=null

func mirar():
 estado=MIRANDO
 pedir(sitio+"latest/download/version.json",[],65536,func(r,codigo,_c,cuerpo):
  soltar();estado=NADA
  if r!=HTTPRequest.RESULT_SUCCESS or codigo!=200:return # sin red se juega igual
  aceptar(JSON.parse_string(cuerpo.get_string_from_utf8())))

# Nada de lo que diga el servidor se usa sin comprobar.
func aceptar(m)->bool:
 if not m is Dictionary or not m.get("numero") is float or not m.get("nombre") is String or not m.get("motor") is String or not m.get("paquetes") is Dictionary:return false
 if int(m.numero)<=carga.numero() or int(m.numero)==carga.mala() or m.nombre.length()>24:return false
 nueva={"numero":int(m.numero),"nombre":m.nombre,"motor":m.motor}
 var p=m.paquetes.get(plataforma())
 # Si cambia el motor hay que bajarse la versión entera de la página.
 if m.motor!=carga.motor():estado=PAGINA;return true
 if not p is Dictionary or not p.get("url") is String or not p.url.begins_with(sitio+"download/") or not p.get("bytes") is float or p.bytes<1. or p.bytes>2e9 or not p.get("sha256") is String or p.sha256.length()!=64 or not p.sha256.is_valid_hex_number():return false
 paquete={"url":p.url,"bytes":int(p.bytes),"sha256":p.sha256.to_lower()}
 # Puede estar bajada de la última vez, a falta de reiniciar.
 var e:Dictionary=carga.leer()
 if int(e.get("numero",0))==nueva.numero:estado=LISTA;return true
 parte=carga.CARPETA+"%d-%s.parte"%[nueva.numero,paquete.sha256.left(8)]
 bajado=mini(tamano(parte),paquete.bytes)
 estado=HAY
 if modo==0:bajar()
 return true
func tamano(ruta:String)->int:
 var f:=FileAccess.open(ruta,FileAccess.READ)
 return f.get_length() if f else 0

func bajar():
 if estado!=HAY:return
 DirAccess.make_dir_recursive_absolute(carga.CARPETA)
 for a in DirAccess.get_files_at(carga.CARPETA):
  if a.ends_with(".parte") and a!=parte.get_file():DirAccess.remove_absolute(carga.CARPETA+a)
 estado=BAJANDO;fallos=0;espera=0.

# En pleno combate no se baja: la red y el disco son para jugar.
func _process(dt:float):
 if estado!=BAJANDO:return
 if tarea>=0:
  if not WorkerThreadPool.is_task_completed(tarea):return
  WorkerThreadPool.wait_for_task_completion(tarea);tarea=-1
  if revisando:revisando=false;terminar();return
  if not bien:fallar()
 espera=maxf(0.,espera-dt)
 if pedido or espera>0. or g.state=="play" or g.net:return
 if bajado>=paquete.bytes:revisando=true;tarea=WorkerThreadPool.add_task(comprobar);return
 var hasta:int=mini(bajado+TROZO,paquete.bytes)-1
 pedir(paquete.url,["Range: bytes=%d-%d"%[bajado,hasta]],TROZO+65536,func(r,codigo,_c,cuerpo):
  soltar()
  if r!=HTTPRequest.RESULT_SUCCESS or codigo!=206 or cuerpo.size()!=hasta-bajado+1:fallar();return
  fallos=0;tarea=WorkerThreadPool.add_task(guardar.bind(cuerpo)))
func fallar():
 fallos+=1;espera=minf(60.,2.**fallos)
 if fallos>=6:estado=HAY;fallos=0
func guardar(cuerpo:PackedByteArray):
 var f:=FileAccess.open(parte,FileAccess.READ_WRITE if FileAccess.file_exists(parte) else FileAccess.WRITE)
 bien=false
 if f==null:return
 f.seek(bajado);f.store_buffer(cuerpo);f.flush()
 bien=f.get_error()==OK
 if bien:bajado+=cuerpo.size()
func comprobar():
 bien=tamano(parte)==paquete.bytes and FileAccess.get_sha256(parte)==paquete.sha256
func terminar():
 var archivo:="%d.pck"%nueva.numero
 if bien and DirAccess.rename_absolute(parte,carga.CARPETA+archivo)==OK and carga.escribir(nueva.merged({"archivo":archivo,"bytes":paquete.bytes,"intentos":0})):estado=LISTA;return
 DirAccess.remove_absolute(parte);bajado=0;estado=HAY
func _exit_tree():
 if tarea>=0:WorkerThreadPool.wait_for_task_completion(tarea);tarea=-1

func texto()->String:
 var n:=str(nueva.get("nombre","")).to_upper()
 match estado:
  HAY:return "BAJAR %s · %d MB"%[n,ceili((paquete.bytes-bajado)/1e6)]
  BAJANDO:return "BAJANDO %s · %d %%"%[n,floori(100.*bajado/paquete.bytes)]
  LISTA:return ("SALIR Y APLICAR %s" if movil() else "REINICIAR CON %s")%n
  PAGINA:return "%s · IR A LA DESCARGA"%n
 return ""
func pulsar():
 match estado:
  HAY:bajar()
  BAJANDO:estado=HAY
  PAGINA:OS.shell_open(sitio+"latest")
  LISTA:
   if not movil():
    # Godot no devuelve sus propias opciones: la pantalla completa se repite a mano.
    var a:=PackedStringArray(["--fullscreen"]) if DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else PackedStringArray()
    a.append_array(OS.get_cmdline_args());var u:=OS.get_cmdline_user_args()
    if not u.is_empty():a.append("--");a.append_array(u)
    OS.set_restart_on_exit(true,a)
   get_tree().quit()
