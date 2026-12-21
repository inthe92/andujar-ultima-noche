extends RefCounted
# Presentación local de Historia. Los sonidos nunca despiertan enemigos ni consumen el RNG del juego.
const A=preload("res://noche/infectados/mordisco.gd")
const M=preload("res://noche/historia.gd")
const PATRULLA=[preload("res://noche/infectados/voces/lamento.wav"),preload("res://noche/infectados/voces/quejido.wav")]
const ALERTA=[preload("res://noche/infectados/voces/ronquido.wav"),preload("res://noche/infectados/voces/bufido.wav")]
const CARRERA=preload("res://noche/infectados/voces/jadeo.wav")
const COFRADE=preload("res://noche/infectados/voces/bramido.wav")
const ATAQUE=[preload("res://noche/infectados/voces/ataque.wav"),preload("res://noche/infectados/voces/furia.wav")]
const MORDIDA=[preload("res://noche/infectados/voces/mordida.wav"),preload("res://noche/infectados/voces/desgarro.wav")]
const DOLOR=preload("res://noche/infectados/voces/dolor.wav")
const FINAL=preload("res://noche/infectados/voces/estertor.wav")
const BOTAS=[preload("res://noche/infectados/voces/bota0.wav"),preload("res://noche/infectados/voces/bota1.wav"),
 preload("res://noche/infectados/voces/bota2.wav"),preload("res://noche/infectados/voces/bota3.wav")]
var pasos=[]
var habilitado=false
var canales=[]
var memoria={}
var azar=RandomNumberGenerator.new()
var silencio=0.
var proxima_alerta=0.
var revision=0.

func preparar(padre):
 for i in 2:
  var pie=AudioStreamPlayer3D.new()
  pie.unit_size=5.5
  pie.max_distance=16.
  pie.max_db=-9.
  padre.add_child(pie)
  pasos.append(pie)
 for i in 3:
  var voz=AudioStreamPlayer3D.new()
  voz.name="VozInfectado%d"%i
  voz.unit_size=7.
  voz.max_distance=28.
  voz.max_db=-6.
  padre.add_child(voz)
  canales.append({"voz":voz,"actor":null,"prioridad":0,"db":0.})

func pisar(g,e,izquierda):
 if not habilitado or e.p.distance_squared_to(g.pos)>16.*16.:return
 for pie in pasos:
  if pie.playing:continue
  var libre=g.district.visible(g.camera.global_position,e.p+Vector3.UP*.38)
  pie.global_position=e.p+Vector3.UP*.08
  pie.stream=BOTAS[azar.randi_range(0,1)*2+int(izquierda)]
  pie.volume_db=(-7. if e.mordisco.corriendo else -12.)-(0. if libre else 12.)
  pie.pitch_scale=azar.randf_range(.85,1.02)*(.86 if e.mordisco.cofrade else 1.)
  pie.play()
  break

func parar():
 habilitado=false
 for pie in pasos:
  if pie.playing:pie.stop()
 for c in canales:
  if c.actor!=null:c.voz.stop()
  c.actor=null

func reiniciar():
 parar()
 memoria.clear()
 silencio=0.
 proxima_alerta=0.
 revision=0.

func situar(c,g,revisar):
 var e=c.actor
 var boca=e.p+Vector3.UP*(e.mordisco.altura()*.88 if e.life>0 else .44)
 c.voz.global_position=boca
 if revisar:
  var libre=g.district.visible(g.camera.global_position,boca)
  c.voz.attenuation_filter_cutoff_hz=9000. if libre else 1150.
  c.voz.attenuation_filter_db=-8. if libre else -28.
  c.voz.volume_db=c.db if libre else c.db-12.

func sonar(g,e,clip,db,prioridad):
 var libre=null
 for c in canales:
  if c.actor!=null and c.actor.id==e.id:
   if c.prioridad>prioridad:return
   libre=c
   break
  if libre==null or (libre.actor!=null and (c.actor==null or c.prioridad<libre.prioridad)):libre=c
 if libre.actor!=null and libre.prioridad>prioridad:return
 var a=e.mordisco
 var tono=1.13 if a.mujer else (.82 if a.cofrade else (.92 if a.sanitario else 1.))
 libre.actor=e
 libre.prioridad=prioridad
 libre.db=db
 libre.voz.stop()
 libre.voz.stream=clip
 libre.voz.pitch_scale=tono*azar.randf_range(.94,1.05)
 situar(libre,g,true)
 libre.voz.play()
 silencio=azar.randf_range(8.,14.)

func avanzar(g,dt):
 var m=g.sim.rescue
 if not m or g.state!="play" or g.map or g.muted or g.automatic or g.screenshots or m.reading or m.step_id<M.VOCES or m.step_id>=M.SENAL or (g.portada and g.portada.visible) or (g.cajas and g.cajas.showing>=0):
  parar()
  return
 habilitado=true
 silencio-=dt
 proxima_alerta-=dt
 revision-=dt
 for c in canales:
  if c.actor==null:continue
  if not c.voz.playing:c.actor=null
  else:situar(c,g,revision<=0.)
 if revision<=0.:revision=.18
 var cercano=null
 var radio=18.*18.
 for e in g.sim.enemies:
  if not e.has("mordisco"):continue
  var a=e.mordisco
  if not memoria.has(e.id):
   memoria[e.id]={"fase":A.LIBRE,"alerta":false,"vida":e.life,"aviso":0.,"dolor":0.,"variante":e.id%2}
  var anterior=memoria[e.id]
  var cambio=anterior.fase!=a.estado
  var detecta=e.awake and not anterior.alerta
  var muerte=e.life<=0 and anterior.vida>0
  anterior.fase=a.estado
  anterior.alerta=e.awake
  anterior.vida=e.life
  var d=e.p.distance_squared_to(g.pos)
  if d>28.*28.:continue
  if muerte:
   sonar(g,e,FINAL,-10.,5)
  elif e.life<=0:continue
  elif cambio and a.estado==A.MORDISCO:
   sonar(g,e,MORDIDA[anterior.variante],-8.,4)
   anterior.variante=1-anterior.variante
  elif cambio and a.estado==A.AVISO:
   sonar(g,e,ATAQUE[anterior.variante],-10.,3)
  elif cambio and a.estado==A.HERIDO and m.elapsed>=anterior.dolor:
   anterior.dolor=m.elapsed+1.6
   sonar(g,e,DOLOR,-13.,2)
  elif detecta and proxima_alerta<=0. and m.elapsed>=anterior.aviso:
   anterior.aviso=m.elapsed+12.
   proxima_alerta=2.5
   sonar(g,e,COFRADE if a.cofrade else ALERTA[anterior.variante],-3.,1)
  elif silencio<=0. and d<radio and a.estado==A.LIBRE and (m.step_id!=M.VOCES or e.awake):
   cercano=e
   radio=d
 if silencio<=0. and cercano!=null:
  var clip=CARRERA if cercano.mordisco.corriendo else PATRULLA[azar.randi_range(0,1)]
  sonar(g,cercano,clip,-13.,0)
