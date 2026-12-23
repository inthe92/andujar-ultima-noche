extends Node3D
# Capa sonora espacial: las voces proceden de enemigos reales de la oleada.
const CLIPS=[
 preload("res://noche/infectados/voces/lamento.wav"),
 preload("res://noche/infectados/voces/ronquido.wav"),
 preload("res://noche/infectados/voces/quejido.wav"),
 preload("res://noche/infectados/voces/bufido.wav"),
 preload("res://noche/infectados/voces/jadeo.wav")
]
const ATAQUES=[preload("res://noche/infectados/voces/ataque.wav"),preload("res://noche/infectados/voces/furia.wav"),preload("res://noche/infectados/voces/bramido.wav")]
const FINAL=[preload("res://noche/infectados/voces/dolor.wav"),preload("res://noche/infectados/voces/estertor.wav")]
const MAX_FUENTES=7
var fuentes:Array[AudioStreamPlayer3D]=[]
var asignadas:Dictionary={}
var cooldowns:Dictionary={}
var fases:Dictionary={}
var tiempo:=0.
var siguiente:=.15
var rng=RandomNumberGenerator.new()
var total_voces:=0
var total_ataques:=0
var total_muertes:=0
var voces_brutal:Array=[]
var fin_brutal:Array=[]
func preparar():
 rng.randomize()
 var base=ProjectSettings.globalize_path("res://noche/arcade/recursos_brutal/monstruos/voces/")
 for n in ["ZCSIT1","ZCSIT2","ZCSIT3","ZCSIT4","ZSPACT1","ZSPACT2"]:
  var path=base+n+".ogg"
  if FileAccess.file_exists(path):
   var snd=AudioStreamOggVorbis.load_from_file(path)
   if snd:voces_brutal.append(snd)
 for n in ["DSPODTH1","DSPODTH2","DSPODTH3","ZSPDTH1","ZSPDTH2"]:
  var path=base+n+".ogg"
  if FileAccess.file_exists(path):
   var snd=AudioStreamOggVorbis.load_from_file(path)
   if snd:fin_brutal.append(snd)
 for i in MAX_FUENTES:
  var s=AudioStreamPlayer3D.new()
  s.name="VozZombie%d"%i
  s.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
  s.unit_size=4.5
  s.max_distance=25.
  s.max_db=-5.
  s.panning_strength=1.
  add_child(s)
  fuentes.append(s)
func reiniciar():
 for s in fuentes:s.stop()
 asignadas.clear()
 cooldowns.clear()
 fases.clear()
 tiempo=0.
 siguiente=.15
 total_voces=0
 total_ataques=0
 total_muertes=0
func detener():
 for s in fuentes:
  if s.playing:s.stop()
 asignadas.clear()
func libre(e_id:int,urgente:bool)->AudioStreamPlayer3D:
 for f in fuentes:
  if not f.playing or asignadas.get(f,{}).get("id",-1)==e_id and urgente:return f
 if urgente:
  for f in fuentes:
   if not asignadas.get(f,{}).get("urgente",false):return f
 return null
func sonar(g,e,clips:Array,urgente:bool,db:float,seguir:bool=true)->bool:
 var f=libre(e.id,urgente)
 if f==null:return false
 f.stop()
 var seleccion=clips
 var brutal=str(e.get("brutal",""))
 if brutal in ["zombi","escopetero"]:
  if e.life<=0 and not fin_brutal.is_empty():seleccion=fin_brutal
  elif not voces_brutal.is_empty():seleccion=voces_brutal
 f.stream=seleccion[rng.randi_range(0,seleccion.size()-1)]
 f.global_position=e.p+Vector3.UP*1.35
 var visible:bool=g.district.visible(g.pos+Vector3.UP*1.48,f.global_position)
 f.pitch_scale=rng.randf_range(.85,1.14)*(1.08 if e.k in [1,7,8] else .93 if e.k in [2,3] else 1.)
 if brutal in ["pinky","baron","cyber"]:f.pitch_scale*=.72
 elif brutal in ["caco","revenant"]:f.pitch_scale*=.85
 f.attenuation_filter_cutoff_hz=8500. if visible else 1300.
 f.attenuation_filter_db=-8. if visible else -20.
 f.volume_db=db-(0. if visible else 6.)
 asignadas[f]={"id":e.id,"urgente":urgente,"seguir":seguir}
 f.play()
 cooldowns[e.id]=tiempo+rng.randf_range(1.7,3.8)
 return true
func avanzar(g,dt:float):
 if g.state!="play" or g.muted or g.hp<=0 or g.tour:
  detener()
  return
 tiempo+=minf(dt,.1)
 var presentes={}
 var candidatos=[]
 for e in g.sim.enemies:
  presentes[e.id]=e
  var dist:float=e.p.distance_squared_to(g.pos)
  if dist>25.*25.:continue
  var fase=2 if e.life<=0 else (1 if e.get("charge",0.)>0. or e.get("release",0.)>0. else 0)
  var anterior:int=fases.get(e.id,0)
  fases[e.id]=fase
  if fase==2 and anterior!=2:
   if sonar(g,e,FINAL,true,-7.,false):total_muertes+=1
  elif fase==1 and anterior==0 and dist<14.*14.:
   if sonar(g,e,ATAQUES,true,-7.):total_ataques+=1
  if e.life>0 and dist<22.*22. and cooldowns.get(e.id,-1.)<=tiempo and not asignadas.values().any(func(a):return a.id==e.id):candidatos.append([dist,e])
 for f in fuentes:
  if not f.playing:
   asignadas.erase(f)
   continue
  var a=asignadas.get(f,{})
  if a.get("seguir",false) and presentes.has(a.get("id")):
   f.global_position=presentes[a.id].p+Vector3.UP*1.35
 for id in cooldowns.keys():
  if not presentes.has(id):cooldowns.erase(id)
 for id in fases.keys():
  if not presentes.has(id):fases.erase(id)
 siguiente-=minf(dt,.1)
 if siguiente>0. or candidatos.is_empty():return
 candidatos.sort_custom(func(a,b):return a[0]<b[0])
 var e=candidatos[rng.randi_range(0,mini(3,candidatos.size()-1))][1]
 if sonar(g,e,CLIPS,false,-11.):total_voces+=1
 siguiente=rng.randf_range(.25,.55) if candidatos.size()>6 else rng.randf_range(.65,1.25)
