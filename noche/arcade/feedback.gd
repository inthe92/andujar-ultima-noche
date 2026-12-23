extends RefCounted
# Confirmaciones audiovisuales puramente locales, sin modificar la puntería.
const HIT=1
const CRITICAL=2
const KILL=3
const DURATION=.26
var seen:=0
var last_kind:=0
var last_count:=0
var started:=-10.
var last_sound:=-10.

static func registrar(p:Dictionary,kind:int,amount:int=1):
 p.arcade_confirm_seq=int(p.get("arcade_confirm_seq",0))+1
 p.arcade_confirm_kind=kind
 p.arcade_confirm_count=amount
 p.hit=maxf(float(p.get("hit",0.)),.16)

func observar(p:Dictionary,clock:float)->int:
 var numero=int(p.get("arcade_confirm_seq",0))
 if numero<seen:
  seen=0;last_kind=0;last_count=0;started=-10.;last_sound=-10.
 if numero==seen:return 0
 seen=numero
 last_kind=clampi(int(p.get("arcade_confirm_kind",HIT)),HIT,KILL)
 last_count=maxi(1,int(p.get("arcade_confirm_count",1)))
 started=clock
 # Muchos impactos en la misma ráfaga no saturan el mezclador.
 if clock-last_sound<.095 and last_kind!=KILL:return 0
 if clock-last_sound<.05:return 0
 last_sound=clock
 return last_kind

func intensidad(clock:float)->float:
 return maxf(0.,1.-(clock-started)/DURATION) if last_kind>0 else 0.

static func sonido(kind:int)->AudioStreamWAV:
 # Tono de videojuego original: clic corto de acierto y confirmación de baja
 # más grave y con segundo armónico. Se crea una sola vez al entrar.
 var rate=22050
 var dur=.072 if kind==HIT else (.105 if kind==CRITICAL else .145)
 var length=roundi(dur*rate)
 var data=PackedByteArray();data.resize(length*2)
 var seed_=RandomNumberGenerator.new();seed_.seed=913+kind
 var base=480. if kind==HIT else (700. if kind==CRITICAL else 240.)
 for i in length:
  var t=float(i)/rate
  var env=clampf(t/.004,0.,1.)*pow(maxf(0.,1.-t/dur),2.)
  var x=.42*sin(TAU*base*t)+.21*sin(TAU*(base*1.52)*t)
  x+=.19*seed_.randf_range(-1.,1.)*exp(-t*54.)
  if kind==KILL:x+=.20*sin(TAU*420.*maxf(0.,t-.032))*smoothstep(.028,.038,t)
  data.encode_s16(i*2,roundi(clampf(x*env,-1.,1.)*32767.))
 var snd=AudioStreamWAV.new()
 snd.format=AudioStreamWAV.FORMAT_16_BITS;snd.mix_rate=rate;snd.stereo=false;snd.data=data
 return snd
