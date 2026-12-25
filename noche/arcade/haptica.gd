extends RefCounted
## Respuesta local y opcional. No cambia la simulación ni los controles.
const Arms=preload("res://noche/armas.gd")
const DISPARO=1
const SALTO=2
const RECOGIDA=3
const IMPACTO=4
const BAJA=5
const HERIDA=6
const SELECTOR=7
const REMATE=8
var habilitada=true
var movil=false
var lista=false
var ultima=-100.
var prioridad=0
var duracion=0.
var visto=0
var mando=-1
var mezcla=null # en la Deck, los sucesos van a su mezclador por capas

func configurar():
 if lista:return
 lista=true
 habilitada=not "--sin-vibracion" in OS.get_cmdline_user_args()
 movil=OS.has_feature("android") or OS.has_feature("ios")
 if OS.has_feature("web"):
  # Safari no ofrece Vibration API; detectar capacidad, no modelo de iPhone.
  movil=bool(JavaScriptBridge.eval("typeof navigator.vibrate === 'function'"))
  habilitada=habilitada and not bool(JavaScriptBridge.eval("new URLSearchParams(location.search).get('vibracion') === '0'"))

static func perfil(tipo:int,gun:int)->Vector3:
 # x = motor fino; y = motor grave/intensidad; z = segundos.
 match tipo:
  SELECTOR:return Vector3(.20,.045,.024)
  HERIDA:return Vector3(.65,.82,.105)
  REMATE:return Vector3(1.,1.,.14)
  BAJA:return Vector3(.65,.40,.056)
  IMPACTO:return Vector3(.44,.16,.029)
  RECOGIDA:return Vector3(.27,.12,.026)
  SALTO:return Vector3(.23,.30,.035)
  DISPARO:
   match gun:
    Arms.SIDEARM:return Vector3(.28,.11,.022)
    Arms.SHOTGUN,Arms.DOBLE:return Vector3(.58,.68,.070)
    Arms.RIFLE:return Vector3(.30,.16,.018)
    Arms.BALLESTA:return Vector3(.50,.45,.055)
    Arms.BRUSH,Arms.DESBROZADORA:return Vector3(.24,.22,.025)
    Arms.SHAKER:return Vector3(.48,.52,.048)
    Arms.LANZACOHETES:return Vector3(.64,.76,.088)
 return Vector3.ZERO

func observar(p:Dictionary,antes:Array,herida:bool,activo:bool)->int:
 var seq=int(p.get("arcade_confirm_seq",0))
 var contacto=seq>visto
 visto=seq
 if not activo:return 0
 if herida:return HERIDA
 if int(p.get("kills",0))>int(antes[3]):return BAJA
 if contacto:return BAJA if int(p.get("arcade_confirm_kind",1))==3 else IMPACTO
 if int(p.get("collect",0))>int(antes[1]):return RECOGIDA
 if int(p.get("leaps",0))>int(antes[2]):return SALTO
 if int(p.get("shots",0))>int(antes[0]):return DISPARO
 return 0

func admitir(tipo:int,gun:int,reloj:float)->Vector3:
 if tipo<=0:return Vector3.ZERO
 if reloj<ultima:ultima=-100.;prioridad=0;duracion=0.
 # Un evento importante puede sustituir uno leve; jamás vibración continua.
 var importancia=RECOGIDA if tipo==SELECTOR else tipo
 if reloj-ultima<maxf(.095,duracion) and importancia<=prioridad:return Vector3.ZERO
 if reloj-ultima<.035:return Vector3.ZERO
 var pulso=perfil(tipo,gun)
 if pulso.z<=0.:return Vector3.ZERO
 ultima=reloj;prioridad=importancia;duracion=pulso.z
 return pulso

func emitir(tipo:int,gun:int,reloj:float):
 configurar()
 if mezcla:
  if habilitada:mezcla.recibir(tipo,perfil(tipo,gun))
  return
 if not habilitada or tipo<=0 or DisplayServer.get_name()=="headless":return
 var pads=Input.get_connected_joypads()
 if not movil and pads.is_empty():return
 if OS.has_feature("web") and bool(JavaScriptBridge.eval("document.hidden")):return
 var pulso=admitir(tipo,gun,reloj)
 if pulso.z<=0.:return
 if not pads.is_empty():
  mando=pads[0]
  Input.start_joy_vibration(mando,pulso.x,pulso.y,pulso.z)
 elif movil:
  Input.vibrate_handheld(roundi(pulso.z*1000.),maxf(pulso.x,pulso.y))

func cancelar():
 if mezcla:mezcla.callar()
 if mando>=0 and mando in Input.get_connected_joypads():Input.stop_joy_vibration(mando)
 mando=-1
 if lista and habilitada and movil:Input.vibrate_handheld(0)
 ultima=-100.;prioridad=0;duracion=0.
