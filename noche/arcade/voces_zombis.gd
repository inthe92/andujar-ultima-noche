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
# 7 grabaciones CC0 adicionales, con identidad por familia y no sólo tono.
const CC0_PATH="res://noche/arcade/voces_cc0/"
const CC0=["goblin_growl","goblin_scream","goblin_snarl","small_warning","small_attack1","small_attack2","monster_attack"]
const PERFILES={
 "romero":["humano",.82],"romera":["humano",1.06],"borracha_infernal":["humano",1.15],"puntero_cruz":["humano",.92],
 "cofrade":["ritual",.77],"nazareno_fuego":["ritual",.89],"tamborilero_animas":["ritual",.96],"virgen_noche":["ritual",.67],
 "cofrade_maza":["pesado",.67],"portador_trono":["pesado",.61],"mayordomo_caos":["pesado",.73],"herrero_yunque":["pesado",.81],
 "caballo":["bestia",.64],"paloma":["alada",1.32],"cantora_saetas":["alada",1.08],"demonio_alada":["alada",.90],
 "nodriza":["ritual",1.22],"egilona":["ritual",1.34],"serpiente":["bestia",.78],"atlante":["pesado",.55],"decapitado":["pesado",.84],"comediante":["humano",1.18],"bruja":["ritual",1.12],"olivo":["pesado",.50],"compania":["ritual",.60],"anima":["ritual",1.30],"trepador":["bestia",1.04],"trepador_mayor":["bestia",.72],"tonelero":["pesado",.90],"carretero":["pesado",.64],"jabali":["bestia",.60],"fogonero":["pesado",.46]
}
# Cada familia tiene varios sonidos locales/CC0 según fase: reposo, ataque,
# muerte. Los tonos son edición no destructiva de las grabaciones existentes.
const FAMILIAS={
 "humano":[[0,2,"goblin_growl"],[10,"goblin_scream","monster_attack"],[20,21,"goblin_scream"]],
 "ritual":[[1,"goblin_snarl","goblin_growl"],[11,"monster_attack","goblin_scream"],[20,"goblin_snarl","goblin_scream"]],
 "pesado":[[1,3,"goblin_snarl"],[12,"goblin_growl","monster_attack"],[21,"goblin_scream","goblin_snarl"]],
 "bestia":[[3,4,"goblin_growl"],[12,"goblin_snarl","goblin_scream"],[20,21,"monster_attack"]],
 "alada":[[2,"small_warning","small_attack1"],["small_attack1","small_attack2","small_warning"],["small_warning","goblin_scream",20]]
}
const MAX_FUENTES=7
var fuentes:Array[AudioStreamPlayer3D]=[]
var asignadas:Dictionary={}
var cooldowns:Dictionary={}
var fases:Dictionary={}
var extras:Dictionary={}
var ultimo_clip:Dictionary={}
var siguiente_ataque:=0.
var siguiente_muerte:=0.
var tiempo:=0.
var siguiente:=.15
var rng=RandomNumberGenerator.new()
var total_voces:=0
var total_ataques:=0
var total_muertes:=0
func preparar():
 rng.randomize()
 for n in CC0:
  var ruta=CC0_PATH+n+".ogg"
  var clip:AudioStream
  if ResourceLoader.exists(ruta):clip=load(ruta)
  elif FileAccess.file_exists(ruta):clip=AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(ruta))
  if clip:extras[n]=clip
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
 ultimo_clip.clear()
 siguiente_ataque=0.;siguiente_muerte=0.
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
 if urgente:
  for f in fuentes:
   if asignadas.get(f,{}).get("id",-1)==e_id:return f
 for f in fuentes:
  if not f.playing:return f
 if urgente:
  for f in fuentes:
   if not asignadas.get(f,{}).get("urgente",false):return f
 return null
func perfil(e)->Array:return PERFILES.get(str(e.get("brutal","")),["humano",1.])
func clips_para(e,estado:int)->Array:
 var lista=[]
 for id in FAMILIAS[perfil(e)[0]][estado]:
  if id is int:
   var clip=FINAL[id-20] if id>=20 else (ATAQUES[id-10] if id>=10 else CLIPS[id])
   lista.append(clip)
  elif extras.has(id):lista.append(extras[id])
 if lista.is_empty():return [CLIPS,ATAQUES,FINAL][estado]
 return lista
func centro(e)->Vector3:return e.p+Vector3.UP*(float(e.brutal_altura)*.63 if e.has("brutal_altura") else 1.35)
func sonar(g,e,clips:Array,urgente:bool,db:float,seguir:bool=true)->bool:
 var f=libre(e.id,urgente)
 if f==null or clips.is_empty():return false
 f.stop()
 var alternativas=clips.filter(func(c):return c!=ultimo_clip.get(e.id))
 if alternativas.is_empty():alternativas=clips
 f.stream=alternativas[rng.randi_range(0,alternativas.size()-1)]
 ultimo_clip[e.id]=f.stream
 f.global_position=centro(e)
 var visible:bool=g.district.visible(g.pos+Vector3.UP*1.48,f.global_position)
 f.pitch_scale=rng.randf_range(.89,1.10)*float(perfil(e)[1])
 if e.get("jefe_arcade",false):f.pitch_scale*=.87
 f.attenuation_filter_cutoff_hz=8500. if visible else 1300.
 f.attenuation_filter_db=-8. if visible else -20.
 f.volume_db=db-(0. if visible else 6.)
 asignadas[f]={"id":e.id,"urgente":urgente,"seguir":seguir}
 f.play()
 cooldowns[e.id]=tiempo+rng.randf_range(2.4,4.7)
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
  if fase==2 and anterior!=2 and tiempo>=siguiente_muerte:
   if sonar(g,e,clips_para(e,2),true,-7.5,false):total_muertes+=1;siguiente_muerte=tiempo+.22
  elif fase==1 and anterior==0 and dist<15.*15. and tiempo>=siguiente_ataque:
   if sonar(g,e,clips_para(e,1),true,-7.):total_ataques+=1;siguiente_ataque=tiempo+.24
  if e.life>0 and e.get("jefe_stun",0.)<=0. and dist<22.*22. and cooldowns.get(e.id,-1.)<=tiempo and not asignadas.values().any(func(a):return a.id==e.id):candidatos.append([dist,e])
 for f in fuentes:
  if not f.playing:
   asignadas.erase(f)
   continue
  var a=asignadas.get(f,{})
  if a.get("seguir",false) and presentes.has(a.get("id")):
   f.global_position=centro(presentes[a.id])
 for id in cooldowns.keys():
  if not presentes.has(id):cooldowns.erase(id)
 for id in fases.keys():
  if not presentes.has(id):fases.erase(id);ultimo_clip.erase(id)
 siguiente-=minf(dt,.1)
 if siguiente>0. or candidatos.is_empty():return
 candidatos.sort_custom(func(a,b):return a[0]<b[0])
 var e=candidatos[rng.randi_range(0,mini(3,candidatos.size()-1))][1]
 if sonar(g,e,clips_para(e,0),false,-11.):total_voces+=1
 siguiente=rng.randf_range(.45,.80) if candidatos.size()>6 else rng.randf_range(.85,1.55)
