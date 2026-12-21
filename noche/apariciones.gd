extends RefCounted
# Percepción local. Solo los adversarios reales viajan en la simulación.
enum {FONDO, CRUCE, FAROL, ESQUINA, MIRADA, TERRAZA}
const Clan=preload("res://noche/cofradia.gd")
# Capataz, romera, peregrino, mantón negro, cordobés y cofrade.
const KINDS=[2,1,6,8,0,9]
const MIN_RANGE=[22.,13.,12.,13.,16.,17.]
const MAX_RANGE=[34.,26.,27.,26.,30.,36.]
const DURATION=[14.,1.85,4.,5.,12.,8.]
var anchors:Array[Vector3]
var figure=Sprite3D.new()
var lamp:Node3D
var saved_color:Color
var used=0
var active=-1
var age=0.
var delay=0.
var scan=0.
var random=RandomNumberGenerator.new()
var away=0.
var approached=false
var level

func _init(game):
 level=game.district
 lamp=game.get_node("Centro/Farolas/FarolaPlaza02")
 var roof=level.Roof
 anchors=[Vector3(18,0,-58),Vector3(67.14,0,-13.25),
  lamp.global_position+Vector3(.87,0,-.45),Vector3(19.45,0,7.63),
  Vector3(11,0,77),roof.FRAME*Vector3(7,roof.HEIGHT,.16)]
 figure.name="Aparicion"
 figure.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 figure.region_enabled=true
 figure.hide()
 game.add_child(figure)
 delay=random.randf_range(24.,42.)

func finish():
 if active==FAROL:lamp.modulate=saved_color
 figure.hide()
 active=-1
 delay=random.randf_range(65.,115.)

func visible_from(cam:Camera3D,p:Vector3):
 return cam.is_position_in_frustum(p) and level.visible(cam.global_position,p)

func consider(cam:Camera3D,sim):
 for e in sim.enemies:
  if e.life>0 and e.p.distance_to(cam.global_position)<(23. if e.awake else 13.):return
 for i in anchors.size():
  if used&(1<<i):continue
  var point=anchors[i]+Vector3.UP*(1.63 if i==TERRAZA else 1.18)
  var d=point.distance_to(cam.global_position)
  if d<MIN_RANGE[i] or d>MAX_RANGE[i] or not visible_from(cam,point):continue
  if i==FAROL and (not lamp.is_visible_in_tree() or lamp.intensidad()<=.01):continue
  # Una tirada por oportunidad, nunca una por fotograma.
  if random.randf()>.55:
   delay=random.randf_range(22.,38.)
   return
  start(i)
  return

func start(i):
 active=i
 used|=1<<i
 age=0.
 away=0.
 approached=false
 if i==FAROL:saved_color=lamp.modulate
 Clan.dress(figure,KINDS[i],false)

func advance(dt,cam,sim):
 if active<0:
  delay-=dt
  scan-=dt
  if used==63 or delay>0. or scan>0.:return
  scan=.35
  consider(cam,sim)
  if active<0:return
 age+=dt
 var duration=DURATION[active]
 var base=anchors[active]
 var eye=cam.global_position
 var distance=eye.distance_to(base)
 var alpha=smoothstep(.0,1.45,age)*(1.-smoothstep(duration-1.,duration,age))
 match active:
  FONDO:
   if distance<17.:approached=true
   if approached:
    away+=dt
    alpha*=1.-smoothstep(.0,.85,away)
    if away>=.85:age=duration
  CRUCE:
   var t=age/duration
   var motion=Vector3(5.24,0,-5.48)
   base+=motion*(t-.5)
   Clan.dress(figure,KINDS[active],int(age*7.)%2==1)
   figure.flip_h=motion.dot(cam.global_basis.x)<0.
   alpha=smoothstep(.0,.21,t)*(1.-smoothstep(.8,1.,t))
  FAROL:
   var pulse=1.-smoothstep(2.24,2.32,age)+smoothstep(2.43,2.57,age)-smoothstep(2.68,2.8,age)+smoothstep(3.12,3.55,age)
   lamp.modulate=Color(saved_color*lerpf(.035,1.,clampf(pulse,0.,1.)),saved_color.a)
   alpha*=1.-smoothstep(2.7,2.8,age)
  ESQUINA:
   base+=Vector3(2.05,0,-1.63)*smoothstep(2.,4.8,age)
  MIRADA:
   if not cam.is_position_in_frustum(base+Vector3.UP):away+=dt
   else:away=0.
   if away>.12:age=duration
 if age>=duration or distance<6.:
  finish()
  return
 figure.position=base+Vector3.UP*(Clan.display_height(KINDS[active])*.5)
 figure.modulate=Color(.32,.355,.39,alpha*.91)
 figure.visible=alpha>.01
