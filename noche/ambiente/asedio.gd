extends Node3D
const Helicopter=preload("res://noche/ambiente/helicoptero.gd")
const ROTOR=preload("res://noche/ambiente/rotor.ogg")
const FIRE=preload("res://noche/ambiente/fuego.ogg")
const CROWD=preload("res://noche/ambiente/panico.ogg")
const SIREN=preload("res://noche/ambiente/sirena.ogg")
const BOOMS=[preload("res://noche/ambiente/estallido.ogg"),preload("res://noche/ambiente/lejano.ogg")]
var aircraft=[]
var sources=[]
var fires=[]
var patrols=[]
var timer=0.
var pass_at=0.
var wave=0
var next_siren=0.
var next_crowd=0.
var next_boom=0.
var active=false
var empty_city=false
var rng=RandomNumberGenerator.new()

func source(clip,db,reach,radius):
 var s=AudioStreamPlayer3D.new()
 s.stream=clip
 s.unit_size=reach
 s.max_distance=radius
 s.volume_db=db
 s.max_db=db+2.
 s.panning_strength=.72
 add_child(s)
 sources.append(s)
 return s

func setup(level,visuales:bool=true):
 for row in level.fires:fires.append(row[0]+Vector3.UP)
 patrols=level.stations[4]
 if visuales:atmosphere()
 source(FIRE,-11.,9.,36.)
 source(SIREN,-12.,24.,100.)
 source(CROWD,-17.,17.,70.)
 source(BOOMS[0],-7.,32.,130.)
 for i in 2:
  var h=Helicopter.new()
  add_child(h)
  aircraft.append(h)
  source(ROTOR,-8.,34.,128.)
 reset()

func reset():
 for s in sources:s.stop()
 for h in aircraft:h.hide()
 timer=0.
 pass_at=0.
 wave=0
 next_crowd=1.5
 next_siren=5.
 next_boom=10.
 active=false

func nearest(points,eye):
 var best=points[0]
 for p in points:
  if eye.distance_squared_to(p)<eye.distance_squared_to(best):best=p
 return best

func launch(eye,heading):
 var angle=heading if wave==0 else rng.randf_range(-PI,PI)
 var ahead=Vector3(sin(angle),0,-cos(angle))
 var across=Vector3(cos(angle),0,sin(angle))*(1 if wave%2==0 else -1)
 var velocity=(across*.9-ahead*.43).normalized()*17.
 for i in 2:
  var h=aircraft[i]
  h.position=eye+ahead*(59.+11*i)-across*(54.+30*i)
  h.position.y=23.+6*i
  h.rotation.y=atan2(-velocity.z,velocity.x)
  h.rotation.z=-.055
  h.set_meta("velocity",velocity)
  h.show()
  var s=sources[4+i]
  s.position=h.position
  s.play(i*1.7)
 wave+=1
 pass_at=timer+rng.randf_range(31.,49.)

func advance(dt,eye,heading,running):
 if active!=running:
  active=running
  for s in sources:s.stream_paused=not active
 if not running:return
 timer+=dt
 if not empty_city and timer>=pass_at:launch(eye,heading)
 for i in 2:
  var h=aircraft[i]
  if not h.visible:continue
  var s=sources[4+i]
  var velocity=h.get_meta("velocity")
  h.position+=velocity*dt
  h.spin(timer+i*.77)
  h.rotation.x=.1*sin(timer*1.2+i)
  s.position=h.position
  s.pitch_scale=.99-i*.09+velocity.dot(h.position.direction_to(eye))*.005
  if h.position.distance_to(eye)>135. and velocity.dot(h.position-eye)>0.:
   h.hide()
   s.stop()
 if fires:
  var fire=sources[0]
  fire.position=nearest(fires,eye)
  if fire.position.distance_to(eye)<36.:
   if not fire.playing:fire.play()
  elif fire.playing:fire.stop()
 if not empty_city and timer>=next_crowd:
  var crowd=sources[2]
  var angle=rng.randf_range(-PI,PI)
  crowd.position=eye+Vector3(sin(angle),0,cos(angle))*22.
  crowd.pitch_scale=rng.randf_range(.85,1.04)
  crowd.play(rng.randf_range(0.,3.))
  next_crowd=timer+rng.randf_range(25.,44.)
 if timer>=next_siren and patrols:
  var siren=sources[1]
  siren.position=nearest(patrols,eye)+Vector3.UP
  siren.pitch_scale=rng.randf_range(.91,1.07)
  siren.play()
  next_siren=timer+rng.randf_range(29.,47.)
 if timer>=next_boom:
  var blast=sources[3]
  var angle=rng.randf_range(-PI,PI)
  blast.position=eye+Vector3(cos(angle),.12,sin(angle))*rng.randf_range(31.,59.)
  blast.stream=BOOMS[rng.randi_range(0,1)]
  blast.pitch_scale=rng.randf_range(.79,1.08)
  blast.play()
  next_boom=timer+rng.randf_range(12.,26.)

func atmosphere():
 var plume=QuadMesh.new()
 plume.size=Vector2(12.,20.)
 var smoke=ShaderMaterial.new()
 smoke.shader=preload("res://noche/ambiente/bruma.gdshader")
 plume.material=smoke
 for p in fires:
  var column=MeshInstance3D.new()
  column.mesh=plume
  column.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  column.position=p+Vector3.UP*9.
  column.visibility_range_begin=8.
  column.visibility_range_end=100.
  column.extra_cull_margin=6.
  add_child(column)
 for ground in [false,true]:
  var quad=QuadMesh.new()
  quad.size=Vector2(6.6,6.6) if ground else Vector2(2.6,1.6)
  var flash=ShaderMaterial.new()
  flash.shader=preload("res://noche/ambiente/destello.gdshader")
  flash.set_shader_parameter("ground",ground)
  quad.material=flash
  for p in patrols:
   var light=MeshInstance3D.new()
   light.mesh=quad
   light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   light.position=p+Vector3.UP*(.058 if ground else 1.65)
   if ground:light.rotation.x=-PI*.5
   light.visibility_range_end=48. if ground else 76.
   add_child(light)
