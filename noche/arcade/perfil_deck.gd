extends RefCounted
# Perfil nativo. Steam Input puede enviar el gyro y el trackpad como ratón.
const OBJETIVO_PORTATIL=90
const OBJETIVO_EXTERNO=120
const MIN_ESCALA=.60
const MAX_ESCALA=1.
var objetivo=OBJETIVO_PORTATIL
var escala=.85
var estable=0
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

func configurar(g,opciones:PackedStringArray):
 objetivo=limite(opciones)
 gyro_activo=not "--sin-gyro" in opciones
 escala=.75 if objetivo==120 else .85
 Engine.max_fps=objetivo
 g.get_viewport().scaling_3d_scale=escala
 Input.use_accumulated_input=false
 if DisplayServer.get_name()!="headless":
  if "--deck-ventana" not in opciones:g.get_window().mode=Window.MODE_FULLSCREEN
  DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 ultimo_ms=Time.get_ticks_msec()
 print("ARCADE DECK · ",objetivo," FPS objetivo · escala 3D ",escala," · audio ",AudioServer.get_speaker_mode())

func ajuste(fps:float)->float:
 if fps<objetivo*.92:
  escala=maxf(MIN_ESCALA,escala-.05);estable=0
 elif fps>=objetivo*.99:
  estable+=1
  if estable>=4:
   escala=minf(MAX_ESCALA,escala+.025);estable=0
 else:estable=0
 return escala

func actualizar(g):
 if DisplayServer.get_name()=="headless" or g.state!="play" or g.rueda_deck.bloqueada():return
 var ahora=Time.get_ticks_msec()
 if ahora-ultimo_ms<2000:return
 ultimo_ms=ahora
 var anterior=escala
 if not is_equal_approx(ajuste(Engine.get_frames_per_second()),anterior):
  g.get_viewport().scaling_3d_scale=escala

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
