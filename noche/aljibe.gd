extends Node3D
const M=preload("res://noche/evacuacion.gd")
const SKIN=preload("res://noche/serpiente.png")
const UP=Vector3.UP
var snake=Sprite3D.new()
var debris
var spray
var pit=MeshInstance3D.new()
var sound=AudioStreamPlayer.new()
var last=""

func _ready():
	snake.texture=SKIN
	snake.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	snake.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	snake.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	snake.pixel_size=5.4/SKIN.get_height()
	snake.region_enabled=true
	add_child(snake)
	pit.mesh=PlaneMesh.new()
	pit.mesh.size=Vector2(9,9)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://noche/brocal.gdshader")
	pit.material_override=mat
	pit.position=M.PIT+UP*.058
	add_child(pit)
	debris=batch(94,BoxMesh.new())
	var drop=SphereMesh.new()
	drop.radial_segments=7
	drop.rings=3
	spray=batch(64,drop)
	add_child(sound)
	visible=false

func batch(count,mesh):
	var node=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=mesh
	mm.instance_count=count
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mesh.material=mat
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm

func cue(key,clip,rate,db):
	if last==key:return
	last=key
	sound.stream=clip
	sound.pitch_scale=rate
	sound.volume_db=db
	sound.play()

func animate(m,clock,running):
	visible=m.boss.life>0.
	sound.stream_paused=not running
	if not visible:
		sound.stop()
		last=""
		return
	var t=M.INTRO-m.entrance
	var lift=smoothstep(.72,2.38,t)
	var height=5.4*lift
	snake.visible=height>.01
	snake.region_rect=Rect2(0,0,SKIN.get_width(),maxf(1.,SKIN.get_height()*lift))
	snake.position=m.boss.p+UP*(height*.5+.04)
	snake.modulate=Color(2.,.5,.4) if m.boss.flash>0. else Color.WHITE
	pit.material_override.set_shader_parameter("opening",smoothstep(.0,1.3,t))
	if t<3.6:eruption(t)
	else:debris.visible_instance_count=0
	if running:
		if t<.76:cue("rumble",preload("res://noche/ambiente/lejano.ogg"),.67,-7.)
		elif t<2.1:cue("break",preload("res://noche/ambiente/estallido.ogg"),.75,-7.)
		elif m.entrance>0.:cue("hiss",preload("res://noche/siseo.wav"),.54,-4.)
		elif m.warning>0.:cue("spit",preload("res://noche/siseo.wav"),1.26,-6.)
		elif m.impact:cue("splash",preload("res://noche/siseo.wav"),1.85,-10.)
	venom(m)

func eruption(t):
	var count=0
	for i in 94:
		var rock=i<26
		var age=t-.64-fmod(i*.347,.58)
		if age<0.:continue
		var axis=Vector3.RIGHT.rotated(UP,i*2.4)
		var y=age*(3.8+fmod(i*1.36,5.)-6.*age)
		if y<0. and not rock:continue
		var p=M.PIT+axis*(1.12+minf(age,.91)*(1.2+fmod(i*.31,2.)))+UP*(maxf(0.,y)+.14)
		var size=Vector3(.38,.17,.35)*(.5+fmod(i*.32,.8)) if rock else Vector3(.075,.24,.075)
		var basis=Basis(axis,minf(age,1.)*i).scaled_local(size*clampf(3.55-t,0.,1.))
		debris.set_instance_transform(count,Transform3D(basis,p))
		debris.set_instance_color(count,Color("946555").lerp(Color("442b29"),fmod(i*.39,1.)) if rock else Color("83ded5"))
		count+=1
	debris.visible_instance_count=count

func arc(m,u):
	var lateral=(m.venom-m.muzzle).cross(UP).normalized()
	return m.muzzle.lerp(m.venom+UP*.09,u)+(lateral*2.7+UP*.92)*u*(1.-u)

func venom(m):
	var count=0
	if m.warning>0.:
		var elapsed=m.flight-m.warning
		# The leading glob hits on the same simulation tick as the area damage.
		for i in 64:
			var u=(elapsed-i*.011)/m.flight
			if u<0.:break
			var p=arc(m,u)
			var radius=.43 if i==0 else .255+sin(i*1.78)*.06
			if i%3==2:
				p+=Vector3(cos(i*5.),sin(i*4.),sin(i))*(.12+u*.88)
				radius=.085+.043*cos(i)
			spray.set_instance_transform(count,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*radius),p))
			spray.set_instance_color(count,[Color("daff40"),Color("48cb0b"),Color("b4ff31")][i%3])
			count+=1
	elif m.impact and m.warning>-.84:
		var age=-m.warning
		for i in 56:
			var axis=Vector3.RIGHT.rotated(UP,i*2.4)
			var y=age*(2.5+fmod(i*.87,4.)-8.*age)
			var p=m.venom+axis*minf(2.64,age*(2.+fmod(i*.57,6.)))+UP*(.077+maxf(y,0.))
			var size=Vector3(.13,.25,.13) if y>0. else Vector3(.69,.055,.69)
			spray.set_instance_transform(count,Transform3D(Basis.IDENTITY.scaled(size*(1.-smoothstep(.49,.84,age))),p))
			spray.set_instance_color(count,Color("baff26") if y>0. else Color("55951a"))
			count+=1
	spray.visible_instance_count=count
