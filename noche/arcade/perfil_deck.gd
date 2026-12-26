extends RefCounted
# Perfil nativo. Steam Input puede enviar el gyro y el trackpad como ratón.
const Luces=preload("res://noche/arcade/luces_nativas.gd")
const Mandos=preload("res://noche/arcade/mandos_deck.gd")
const Vibracion=preload("res://noche/arcade/haptica_deck.gd")
const Nvidia=preload("res://noche/arcade/nvidia.gd")
const OBJETIVO_PORTATIL=90
const OBJETIVO_EXTERNO=120
const MIN_ESCALA=.60
const MAX_ESCALA=1.
# Nitidez y efectos bajan por turnos: nunca se paga todo con resolución.
# En la Deck «TODOS» es a petición: el modo de fábrica se queda en ALTOS.
# En el ordenador, además, los rayos y la niebla que se permiten en cada peldaño.
const ESCALERA_PC=[[1.,5,3,3],[.88,5,3,3],[.80,5,3,2],[.80,5,2,2],[.72,5,1,2],[1.,4,0,1],[.85,4,0,1],[.85,3,0,1],[.77,3,0,1],[.77,2,0,0],[.67,2,0,0],[.67,1,0,0],[.60,0,0,0]]
const ESCALERA=[[1.,4],[1.,3],[.92,3],[.85,3],[.85,2],[.77,2],[.70,2],[.70,1],[.60,1],[.60,0]]
const EFECTOS=["NO","SUAVES","MEDIOS","ALTOS","TODOS","ULTRA"]
const ESCALADOS=["FSR 1","FSR 2","NVIDIA DLSS"]
const PC_TOPE=144
# Menú VÍDEO del ordenador. El primero de cada lista es el de fábrica.
const NITIDECES=[0.,1.,.85,.77,.67,.50] # 0: el freno decide
const LIMITES=[0,30,60,75,90,120,144,165,240] # 0: el ritmo de la pantalla
const VENTANAS=[Vector2i.ZERO,Vector2i(1280,720),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
const BORDES=["NO","FXAA","SMAA","TAA","MSAA 4×"]
const BRILLO_LUZ=["NO","SUAVE","VIVO"]
const BRILLOS=[.7,.8,.9,1.,1.1,1.2,1.3,1.45,1.6]
const CAMPOS=[80,90,100,110,120] # grados en horizontal, en 16:9
# Luces, rayos, niebla, fuego con volumen, bordes, filtro de texturas.
const CALIDADES=[["BAJA",1,0,0,false,0,1],["MEDIA",3,0,1,false,1,2],["ALTA",4,0,1,true,2,3],["ULTRA",5,0,2,true,2,4],["SUPREMA",5,3,3,true,2,4]]
const ESCALERA_GL=[[1.,0],[.88,0],[.77,0],[.67,0],[.60,0]] # sin Vulkan sólo hay resolución
var vulkan=true # luces, sombras y FSR; en OpenGL no existen
var nitidez=0
var limite_pc=0
var vsync=true
var ventana=0
var rayos=0
var niebla=2
var fuego=true
var bordes=2
var filtrado=4
var brillos=2
var pelicula=true
var movimiento=true
var dlss=0
var reflex=1
var brillo=3
var campo=2
var luces=Luces.new()
var mandos=Mandos.new()
var vibracion=Vibracion.new()
var gpu_ms:=0.
var objetivo=OBJETIVO_PORTATIL
var escala=1.
var peldano=0
var efectos=3 # tope elegido en Ajustes
var escalado=0 # FSR 1 respeta el píxel; FSR 2 junta cuadros y limpia los bordes
var escalera:Array=ESCALERA
var pc=false # ordenador: mismas luces y freno, sin mandos ni pantalla completa
var estable=0
var paciencia=4
var acaba_de_subir=0
var ultimo_ms=0
var gyro_activo=true
var gyro_id=-1

static func disponible(opciones:PackedStringArray,nativo:bool,deck_entorno:bool)->bool:
 return nativo and ("--deck" in opciones or "--deck-120" in opciones or deck_entorno)

static func limite(opciones:PackedStringArray)->int:
 return OBJETIVO_EXTERNO if "--deck-120" in opciones else OBJETIVO_PORTATIL

static func stick(v:Vector2,muerta:=.15,curva:=1.0)->Vector2:
 var mag=v.length()
 if mag<=muerta:return Vector2.ZERO
 return v.normalized()*pow(clampf((mag-muerta)/(1.-muerta),0.,1.),curva)

# Una Deck LCD va a 60: pedirle 90 sólo serviría para bajarle la imagen.
static func real(pedido:int,refresco:float)->int:
 return mini(pedido,roundi(refresco)) if refresco>=30. else pedido

func configurar(g,opciones:PackedStringArray):
 objetivo=real(limite(opciones),DisplayServer.screen_get_refresh_rate() if DisplayServer.get_name()!="headless" else -1.)
 gyro_activo=not "--sin-gyro" in opciones
 peldano=3 if objetivo>90 else 0
 Input.use_accumulated_input=false
 luces.montar(g)
 g.haptica_arcade.mezcla=vibracion
 if "--sin-vibracion" in opciones:vibracion.fuerza=0
 var v=g.get_viewport()
 if DisplayServer.get_name()!="headless":
  RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(),true)
  if "--deck-ventana" not in opciones:g.get_window().mode=Window.MODE_FULLSCREEN
  # El ritmo lo marca la pantalla: un tope propio al lado haría cuadros dobles.
  DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
  Engine.max_fps=0
 else:Engine.max_fps=objetivo
 aplicar(g);ultimo_ms=Time.get_ticks_msec()
 print("ARCADE DECK · ",motor()," · ",RenderingServer.get_video_adapter_name()," · ",objetivo," FPS objetivo · escala 3D ",escala," · efectos ",luces.nivel," · audio ",AudioServer.get_speaker_mode())

# Ordenador con Vulkan: la misma imagen que la consola, al ritmo de su pantalla.
func configurar_pc(g):
 pc=true;vulkan=Luces.sirve();escalera=ESCALERA_PC if vulkan else ESCALERA_GL
 if Nvidia.dlss():ESCALADO_FABRICA=2
 de_fabrica()
 luces.montar(g)
 RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(),true)
 ritmo();aplicar(g);ultimo_ms=Time.get_ticks_msec()
 print("ARCADE PC · ",motor()," · ",RenderingServer.get_video_adapter_name()," · ",objetivo," FPS objetivo")

var ESCALADO_FABRICA=1
func de_fabrica():
 efectos=5;escalado=ESCALADO_FABRICA;nitidez=0;limite_pc=0;vsync=true;brillos=2;pelicula=true;movimiento=true;dlss=0;reflex=1;brillo=3;campo=2;peldano=0
 poner_calidad(3)
func poner_calidad(i:int):
 var c=CALIDADES[i];efectos=c[1];rayos=c[2] if Luces.Rayos.sirve() else 0;niebla=c[3];fuego=c[4];bordes=c[5];filtrado=c[6]
# Cuál de las cinco es la que hay puesta; -1 si se ha tocado algo suelto.
func calidad()->int:
 for i in range(CALIDADES.size()-1,-1,-1):
  var c=CALIDADES[i];var r=c[2] if Luces.Rayos.sirve() else 0
  if [efectos,rayos,niebla,fuego,bordes,filtrado]==[c[1],r,c[3],c[4],c[5],c[6]]:
   # Sin rayos, SUPREMA sólo se distingue de ULTRA por la niebla.
   return i
 return -1
func calidad_txt()->String:var i=calidad();return CALIDADES[i][0] if i>=0 else "A MEDIDA"
func usa_dlss()->bool:return escalado==2 and Nvidia.dlss()

# --- Pantalla -------------------------------------------------------------------
func angulo()->float:return rad_to_deg(2.*atan(tan(deg_to_rad(CAMPOS[campo])*.5)/1.7778)) if CAMPOS[campo]!=100 else 68.
func dar_brillo(g):
 var e:Environment=g.camera.environment if g.camera.environment else g.camera.get_world_3d().environment
 if e==null:return
 if not e.has_meta("brillo_base"):e.set_meta("brillo_base",e.adjustment_brightness if e.adjustment_enabled else 1.)
 e.adjustment_enabled=true;e.adjustment_brightness=float(e.get_meta("brillo_base"))*BRILLOS[brillo]

# Fotogramas: el límite elegido o, sin él, lo que dé la pantalla.
func ritmo():
 var pide:int=LIMITES[limite_pc]
 var fps=real(pide if pide>0 else PC_TOPE,DisplayServer.screen_get_refresh_rate()) if vsync else (pide if pide>0 else PC_TOPE)
 objetivo=maxi(30,fps);Engine.max_fps=pide;Nvidia.poner_reflex(reflex,pide)
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
func fijar_nitidez(g):peldano=0;estable=0;aplicar(g)
# Sólo las que caben en el monitor.
static func caben(hueco:Vector2i)->Array:
 return range(VENTANAS.size()).filter(func(i):return i==0 or (VENTANAS[i].x<=hueco.x and VENTANAS[i].y<=hueco.y))
static func rotulo_ventana(i:int)->String:return "AUTOMÁTICA" if i==0 else "%d × %d"%[VENTANAS[i].x,VENTANAS[i].y]
func medir(g):
 var w:Window=g.get_window();var hueco:Rect2i=DisplayServer.screen_get_usable_rect(w.current_screen)
 if ventana not in caben(DisplayServer.screen_get_size(w.current_screen)):ventana=0
 w.size=Vector2i(Vector2(hueco.size)*.75) if ventana==0 else VENTANAS[ventana];w.position=hueco.position+(hueco.size-w.size).max(Vector2i.ZERO)/2
func otra_ventana(g,paso:int):
 var lista=caben(DisplayServer.screen_get_size(g.get_window().current_screen)) if DisplayServer.get_name()!="headless" else range(VENTANAS.size())
 ventana=lista[posmod(lista.find(ventana)+paso,lista.size())]
 if not completa and DisplayServer.get_name()!="headless":medir(g)

var completa:=false
func pantalla(g,entera:bool):
 completa=entera
 if "--ventana" in OS.get_cmdline_user_args():return
 var modo=Window.MODE_FULLSCREEN if entera else Window.MODE_WINDOWED
 var w:Window=g.get_window()
 if w.mode==modo and (entera or ventana==0):return
 w.mode=modo
 if not entera:medir(g)

func tope()->int:return 5 if pc else 4

func aplicar(g):
 var v=g.get_viewport()
 if pc:Nvidia.poner_dlss(escalado==2,dlss)
 var propio:bool=pc and usa_dlss() # DLSS decide su modo y su tamaño
 if not propio:v.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR if not vulkan or not Luces.sirve() else (Viewport.SCALING_3D_MODE_FSR2 if escalado>=1 else Viewport.SCALING_3D_MODE_FSR)
 v.fsr_sharpness=.35
 # Con la nitidez elegida a mano no hay freno: manda quien juega.
 var fija:bool=pc and NITIDECES[nitidez]>0.
 escala=NITIDECES[nitidez] if fija else escalera[peldano][0]
 if not propio:v.scaling_3d_scale=escala
 var e:Array=ESCALERA_PC[0] if fija and vulkan else escalera[peldano]
 luces.resplandece=brillos if pc else 2;luces.poner(mini(efectos,e[1]) if not fija else efectos)
 if not pc:return
 v.anisotropic_filtering_level=filtrado as Viewport.AnisotropicFiltering
 # FSR 2 y DLSS ya juntan cuadros: otro suavizado encima sólo emborrona.
 var b:int=bordes if vulkan and escalado==0 else 0
 v.screen_space_aa=[Viewport.SCREEN_SPACE_AA_DISABLED,Viewport.SCREEN_SPACE_AA_FXAA,Viewport.SCREEN_SPACE_AA_SMAA,Viewport.SCREEN_SPACE_AA_DISABLED,Viewport.SCREEN_SPACE_AA_DISABLED][b]
 v.use_taa=b==3;v.msaa_3d=Viewport.MSAA_4X if b==4 else Viewport.MSAA_DISABLED
 if vulkan:
  luces.trazar(g,mini(rayos,e[2]));luces.dar_volumen(g,mini(niebla,e[3]),fuego and e[1]>=4)
  luces.pelicula(pelicula,movimiento)

# Con el tiempo real de la gráfica se sabe si es ella la que no llega; si va
# sobrada y aun así faltan cuadros, quitarle nitidez no arreglaría nada.
func ajuste(fps:float,gpu:=0.)->float:
 var tope=1000./objetivo
 acaba_de_subir=maxi(0,acaba_de_subir-1)
 if gpu>tope*.92 if gpu>0. else fps<objetivo*.92:
  if acaba_de_subir>0:paciencia=mini(paciencia*2,64)
  peldano=mini(peldano+1,escalera.size()-1);estable=0
 elif gpu<tope*.66 if gpu>0. else fps>=objetivo*.99:
  estable+=1
  if estable>=paciencia and peldano>0:peldano-=1;estable=0;acaba_de_subir=4
 else:estable=0
 escala=escalera[peldano][0]
 return escala

func actualizar(g):
 if DisplayServer.get_name()=="headless" or g.state!="play" or (not pc and g.rueda_deck.bloqueada()):return
 var ahora=Time.get_ticks_msec()
 if ahora-ultimo_ms<1000:return
 ultimo_ms=ahora
 var antes=peldano
 gpu_ms=RenderingServer.viewport_get_measured_render_time_gpu(g.get_viewport().get_viewport_rid())
 if pc and NITIDECES[nitidez]>0.:return
 ajuste(Engine.get_frames_per_second(),gpu_ms)
 if peldano!=antes:aplicar(g)

# Lo que enseña Ajustes para saber cómo va la consola sin salir del juego.
func resumen()->String:
 if pc and not vulkan:return "%s · objetivo %d FPS · nitidez %d %% · sin luces ni sombras: hace falta Vulkan"%[motor(),objetivo,roundi(escala*100.)]
 var con:String=" · rayos %.1f ms"%luces.rayos.ms if luces.con_rayos() and luces.rayos.ms>0. else ""
 return "%s · objetivo %d FPS · %s · %s · luces %s%s%s"%[motor(),objetivo,"nitidez %d %%"%roundi(escala*100.) if not usa_dlss() else "calidad "+Nvidia.CALIDADES[dlss].to_lower(),ESCALADOS[escalado],EFECTOS[luces.nivel].to_lower(),con," · gráfica %.1f ms"%gpu_ms if gpu_ms>0. else ""]

# Si algo impide usar la gráfica con Vulkan, que se vea: lo demás no importa.
static func motor()->String:
 if RenderingServer.get_video_adapter_type()==RenderingDevice.DEVICE_TYPE_CPU:return "SIN GRÁFICA"
 return {"vulkan":"Vulkan","metal":"Metal","d3d12":"Direct3D 12"}.get(RenderingServer.get_current_rendering_driver_name(),"OpenGL")

# La API de sensores se comprobó en Godot 4.7.2. Sólo activar el
# sensor físico; Steam Input virtual utiliza gyro como ratón, sin duplicarlo.
static func delta_gyro(v:Vector3,dt:float)->Vector2:
 if not v.is_finite():return Vector2.ZERO
 var yaw=0. if absf(v.y)<.025 else -v.y
 var pitch=0. if absf(v.x)<.025 else v.x
 return Vector2(yaw,pitch).limit_length(10.)*clampf(dt,0.,.04)*1.25

func gyro(pad:int,dt:float)->Vector2:
 if not gyro_activo or not Input.has_method("has_joy_motion_sensors") or not Input.has_method("get_joy_gyroscope"):return Vector2.ZERO
 if pad not in Input.get_connected_joypads() or Input.get_joy_info(pad).has("steam_input_index"):return Vector2.ZERO
 if gyro_id!=pad:
  gyro_id=pad
  if Input.call("has_joy_motion_sensors",pad):Input.call("set_joy_motion_sensors_enabled",pad,true)
 if not Input.call("has_joy_motion_sensors",pad) or Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)<.3:return Vector2.ZERO
 if Input.has_method("is_joy_motion_sensors_calibrated") and not Input.call("is_joy_motion_sensors_calibrated",pad):return Vector2.ZERO
 var muestra:Vector3=Input.call("get_joy_gyroscope",pad)
 return delta_gyro(muestra,dt)
