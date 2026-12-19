extends Node3D
const M=preload("res://noche/evacuacion.gd")
const SKIN=preload("res://noche/serpiente.png")
const UP=Vector3.UP
var snake=Sprite3D.new()
var gallery=preload("res://noche/refugio.gd").new()
var cut=false
var settled=false
var debris
var water
var spray
var pit=MeshInstance3D.new()
var sound=AudioStreamPlayer.new()
var last=""

func _ready():
	snake.texture=SKIN
	snake.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	snake.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	snake.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	snake.pixel_size=M.SNAKE_HEIGHT/SKIN.get_height()
	snake.region_enabled=true
	add_child(snake)
	pit.mesh=PlaneMesh.new()
	pit.mesh.size=Vector2(9,9)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://noche/brocal.gdshader")
	pit.material_override=mat
	pit.position=M.PIT+UP*.058
	add_child(pit)
	gallery.position=M.PIT
	add_child(gallery)
	debris=batch(60,shard())
	water=batch(68,BoxMesh.new())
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
	if mesh is ArrayMesh:
		mat.albedo_texture=preload("res://andujar/atlas/adoquin.png")
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(0,mat)
	else:mesh.material=mat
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
	visible=m.peak>0
	var drained=visible and m.boss.life<=0.
	if cut!=drained:
		cut=drained
		for path in ["Centro/PlazaEspana/RestosPlaza","Residuos"]:
			var litter=get_parent().get_parent().get_node_or_null(path)
			if litter and litter.material_override:litter.material_override.set_shader_parameter("breach",cut)
		for key in ["marmol","baldosa","adoquin","asfalto"]:
			var ground=get_parent().get_parent().city.material.get(key)
			if ground:ground.set_shader_parameter("breach",cut)
		pit.material_override.set_shader_parameter("drained",cut)
	gallery.visible=drained
	sound.stream_paused=not running
	if not visible:
		settled=false
		sound.stop()
		last=""
		return
	var t=M.INTRO-m.entrance
	var lift=smoothstep(.72,2.38,t)
	var height=M.SNAKE_HEIGHT*lift
	snake.visible=height>.01 and not drained
	snake.region_rect=Rect2(0,0,SKIN.get_width(),maxf(1.,SKIN.get_height()*lift))
	snake.position=m.boss.p+UP*(height*.5+.04)
	snake.modulate=Color(2.,.5,.4) if m.boss.flash>0. else Color.WHITE
	pit.material_override.set_shader_parameter("opening",smoothstep(.0,1.3,t))
	if not settled or t<3.:
		eruption(t)
		settled=t>=3.
	if drained:
		spray.visible_instance_count=0
		sound.stop()
		return
	if running:
		if t<.76:cue("rumble",preload("res://noche/ambiente/lejano.ogg"),.67,-7.)
		elif t<2.1:cue("break",preload("res://noche/ambiente/estallido.ogg"),.75,-7.)
		elif t>=M.CRASH and m.entrance>0.:cue("crash",preload("res://noche/ambiente/estallido.ogg"),.78,-1.)
		elif t>=2.65 and m.entrance>0.:cue("hit",preload("res://noche/ambiente/estallido.ogg"),1.35,-4.)
		elif m.entrance>0.:cue("hiss",preload("res://noche/siseo.wav"),.54,-4.)
		elif m.warning>0.:cue("spit",preload("res://noche/siseo.wav"),1.26,-6.)
		elif m.impact:cue("splash",preload("res://noche/siseo.wav"),1.85,-10.)
	venom(m)

# Broken paving slab with a chipped edge and darker fresh fracture faces.
func shard():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim=[Vector3(-.54,0,-.31),Vector3(-.26,0,-.49),Vector3(.51,0,-.36),Vector3(.44,0,.24),Vector3(.09,0,.5),Vector3(-.48,0,.36)]
	for i in rim.size():
		var a=rim[i]
		var b=rim[(i+1)%rim.size()]
		var c=a*.86+UP*(.78+.22*sin(i*3.8))
		var d=b*.86+UP*(.78+.22*sin(((i+1)%rim.size())*3.8))
		var face=0
		for tri in [[a,b,Vector3.ZERO],[a,c,b],[b,c,d],[c,d,UP]]:
			st.set_color([Color("715042"),Color("be8b6a"),Color("ad795e"),Color("ffead5")][face])
			for v in tri:
				st.set_uv(Vector2(v.x+v.y*.39,v.z+v.y*.45)+Vector2(.5,.5))
				st.add_vertex(v)
			face+=1
	return st.commit()

func eruption(t):
	var stones=0
	var drops=0
	for i in 128:
		var rock=i<60
		var age=t-.64-fmod(i*.347,.58)
		if age<0.:continue
		var axis=Vector3.RIGHT.rotated(UP,i*2.4)
		var lift=3.8+fmod(i*1.36,5.)
		var y=age*(lift-6.*age)
		if not rock:
			if y<0.:continue
			var point=M.PIT+axis*(1.12+age*1.5)+UP*y
			water.set_instance_transform(drops,Transform3D(Basis.IDENTITY.scaled(Vector3(.075,.24,.075)),point))
			water.set_instance_color(drops,Color("83ded5"))
			drops+=1
			continue
		# Keep the northern lip clear for the stairway.
		if axis.z<0. and absf(axis.x)<.54:axis.x=signf(axis.x+.001)*.78
		axis=axis.normalized()
		var radius=1./maxf(absf(axis.x)/1.97,absf(axis.z)/3.12)
		var stop=lift/6.
		var u=minf(age/stop,1.)
		var dist=lerpf(1.,radius+fmod(i*.618,1.42),u)
		var bounce=age-stop
		if bounce>0.:y=maxf(0.,bounce*(1.39-6.*bounce))
		var p=M.PIT+axis*dist+UP*(maxf(0.,y)+.035)
		var k=.32+fmod(i*.347,1.04)
		var size=Vector3(.58*k,.19*k,.38*k)
		var basis=(Basis(UP,i*1.8)*Basis(Vector3.RIGHT,TAU*u)).scaled_local(size)
		debris.set_instance_transform(stones,Transform3D(basis,p))
		debris.set_instance_color(stones,Color("ffdbb3").lerp(Color("ac7663"),fmod(i*.39,1.)))
		stones+=1
	debris.visible_instance_count=stones
	water.visible_instance_count=drops

func arc(m,u):
	var lateral=(m.venom-m.muzzle).cross(UP).normalized()
	var arc_height=7.5 if m.venom.y>=M.Roof.HEIGHT else .92
	return m.muzzle.lerp(m.venom+UP*.09,u)+(lateral*2.7+UP*arc_height)*u*(1.-u)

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
