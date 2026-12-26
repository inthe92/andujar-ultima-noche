extends Node
const Idioma=preload("res://noche/idioma/idioma.gd")
@export var sin_npc := true
const Suave=preload("res://noche/arcade/suavizado.gd")
const Walk=preload("res://noche/marcha.gd")
const Clan=preload("res://noche/cofradia.gd")
const Behavior=preload("res://noche/conducta.gd")
var carnage=preload("res://noche/impactos.gd").new()
const Arms=preload("res://noche/armas.gd")
var hands:Texture2D
var vista_armas:Node3D
var arcade_mode:=false
var sombras_arcade:MultiMeshInstance3D
var perfil_deck:=false
var paleta_arcade=preload("res://noche/arcade/paleta.gd").new()
var vista_brutal
var vista_suave:Control
var vista_suave_medidas:=Vector3.ZERO
var arcade_hud
var feedback_arcade=preload("res://noche/arcade/feedback.gd").new()
const BRUSH_HANDS=preload("res://noche/desbrozadora.png")
const SHAKER_HANDS=preload("res://noche/vareador.png")
const HEAD_ITEM=preload("res://noche/cabezal_repuesto.png")
var weapon={}
var reload_pressed=false
var previous_sound=[0,0.,0.]
var previous_head_left=Arms.BRUSH_LIFE
var previous_head_spares=0
var head_break_fx=0.
var previous_shaker_battery=Arms.SHAKER_BATTERY
var cases=[]
const COLORS=["ffcf64","81ebd5","ff7154"]
const KEYS=["ÁMBAR","JADE","CARMESÍ"]
var route=preload("res://andujar/ruta.gd").new()
var city=preload("res://andujar/ciudad.gd").new()
var data=[]
var camera
var hud=Control.new()
var clock=0.0
var state="title"
var end=0.
var gates=[]
var stage=0
var gate_node
var trail=[]
var foes=[]
var tour=false
var loot=[]
var travel_loot_rng=RandomNumberGenerator.new()
var projectiles=[]
var enemy_sounds={}
var burn=[]
var s=0.
var lateral=0.
var pos=Vector3.ZERO
var yaw=0.
var pitch=0.
var speed=Vector3.ZERO
var rise=0.
var vz=0.
var jump=false
var firing=false
var gun=1
var shells=16
var hp=100
var armour=25
var killed=0
var hurt=0.
var screen_damage=preload("res://noche/dano_pantalla.gd").new()
var cooldown=0.
var flash=0.
var marker=0.
var steps=0.
var notice=""
var msg_time=0.
var voices={}
var lines
var brush_motor
var shaker_motor
var fx=[]
var channel=0
var muted=false
var music:AudioStreamPlayer
var checkpoint=0.
var checkpoint_kills=0
var pad_input=preload("res://noche/tactil.gd").new()
var touch=false
var map=false
var automatic=false
var screenshots=false
var elapsed=0.
var running=true
var previous_floor=0.
var rng=RandomNumberGenerator.new()
var total=0
var time_since_cry=0.
var fire_mesh=QuadMesh.new()
var fire_mats=[]
var sprites=[]
var pickups=[]
var hud_font=ThemeDB.fallback_font

func read(path):
	return JSON.parse_string(FileAccess.get_file_as_string("res://andujar/"+path))

func fit_window():
	var win=get_window()
	var wanted=Vector2i(486,864) if win.size.y>win.size.x else Vector2i(960,540)
	if win.content_scale_size!=wanted:win.content_scale_size=wanted
	if hud.is_inside_tree() and pad_input.layout(hud.size):jump=false

func lost_focus():
	if touch and state=="play" and not automatic and not screenshots:stop("pause")

func _ready():
	pad_input.arcade=arcade_mode
	fit_window()
	var index=read("route.json")
	for name_ in index.segments:data.append(read("data/"+name_))
	route.build(data,index.px_per_unit,false)
	end=route.metres(route.finish)
	gates=[route.join_points[2]/12-route.start/12+48,route.join_points[7]/12-route.start/12+16,end-8]
	for i in ceili(end)+2:trail.append(at(i,0))
	add_child(city)
	city.setup(self)
	camera=city.cam
	camera.fov=71
	vista_armas=preload("res://noche/viewmodel/vista.gd").new()
	camera.add_child(vista_armas)
	vista_armas.preparar(self)
	if arcade_mode and ResourceLoader.exists("res://noche/arcade/vista_brutal.gd"):
		vista_brutal=load("res://noche/arcade/vista_brutal.gd").new()
	if not has_node("Centro"):
		fire_mesh.size=Vector2(1,1)
		for i in 9:
			var mat=ShaderMaterial.new()
			mat.shader=preload("res://noche/fuego.gdshader")
			mat.set_shader_parameter("phase",i*4.73)
			fire_mats.append(mat)
		for i in 36:
			var mesh=MeshInstance3D.new()
			mesh.mesh=fire_mesh
			mesh.material_override=fire_mats[i%9]
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mesh)
			burn.append(mesh)
	carnage.arcade_ligero=arcade_mode
	add_child(carnage)
	for i in (45 if has_node("Centro") else 40):
		var sp=Sprite3D.new()
		sp.hide()
		sp.region_enabled=true
		sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sp.alpha_scissor_threshold=.43
		sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		add_child(sp)
		var shade:Node3D
		if arcade_mode:
			# Las sombras conservan dimensiones, posición y material; las
			# transformaciones son proxies sin una geometría por enemigo.
			if not sombras_arcade:preparar_sombras_arcade()
			shade=Node3D.new()
			shade.hide()
			add_child(shade)
		else:
			shade=solid(Vector3.ONE,"170d1b")
			var disc=CylinderMesh.new()
			disc.material=shade.mesh.material
			disc.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			disc.material.albedo_color=Color(.037,.021,.051,.77)
			disc.height=.01
			disc.radial_segments=18
			shade.mesh=disc
		var gear=Clan.icon()
		add_child(gear)
		sprites.append([sp,shade,gear])
	if not has_method("draw_arena"):
		for i in 5:pickups.append(cache_box(i))
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if arcade_mode:
		hud.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		vista_suave=Control.new()
		vista_suave.name="SpriteArmaSuave"
		vista_suave.mouse_filter=Control.MOUSE_FILTER_IGNORE
		vista_suave.show_behind_parent=true
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://noche/arcade/borde_canvas.gdshader")
		vista_suave.material=mat
		hud.add_child(vista_suave)
		vista_suave.draw.connect(_pintar_arma_suave)
	hud.draw.connect(paint)
	touch=not perfil_deck and ((DisplayServer.is_touchscreen_available() and not (arcade_mode and OS.has_feature("pc"))) or (arcade_mode and (OS.has_feature("mobile") or "--tactil" in OS.get_cmdline_user_args())))
	carnage.movil_ligero=arcade_mode and touch
	if carnage.sangre:carnage.sangre.movil=touch;carnage.sangre.iluminar(city.heat)
	pad_input.layout(hud.size)
	get_window().focus_exited.connect(lost_focus)
	for key in ["pistola","bomba","herida","recoge","grito","paso","salto","impacto","cerrojo","cartucho","cargador","laton","descarga","cabezal_roto"]:
		voices[key]=load("res://noche/"+key+".wav")
	if arcade_mode:
		voices.siseo=load("res://noche/siseo.wav") # soplido del lanzallamas
		for kind in [1,2,3]:voices["confirmacion_"+str(kind)]=feedback_arcade.sonido(kind)
	if arcade_mode and vista_brutal:
		for pair in [["pistola","pistola"],["bomba","escopeta"],["fusil_arcade","fusil"],["cerrojo","cerrojo"],["cartucho","cartucho"],["cargador","cargador"],["hacha_arcade","hacha"]]:
			var snd:AudioStream=vista_brutal.sonido(pair[1])
			if snd:voices[pair[0]]=snd
		for i in range(Arms.COUNT,mini(Arms.ARCADE_COUNT,vista_brutal.ALIAS.size())):
			var snd:AudioStream=vista_brutal.sonido(vista_brutal.ALIAS[i])
			if snd:voices["extra_"+str(i)]=snd
	for i in 10:
		var pl=AudioStreamPlayer.new()
		if arcade_mode:pl.bus="ArcadeFX"
		add_child(pl)
		fx.append(pl)
	brush_motor=looping_motor("res://noche/desbrozadora.wav")
	shaker_motor=looping_motor("res://noche/vareador.wav")
	if arcade_mode:
		brush_motor.bus="ArcadeFX"
		shaker_motor.bus="ArcadeFX"
	if arcade_mode and vista_brutal:
		var motor:AudioStream=vista_brutal.sonido("sierra_loop")
		if motor:
			if motor is AudioStreamOggVorbis:motor.loop=true
			brush_motor.stream=motor
	lines=preload("res://noche/frases.gd").new(self)
	music=AudioStreamPlayer.new()
	music.name="MusicaFondo"
	if not arcade_mode and ResourceLoader.exists("res://noche/rusty_piano_drones.mp3"):music.stream=load("res://noche/rusty_piano_drones.mp3")
	# Decodificar sobre la marcha evita cargar dos minutos de PCM en el móvil.
	music.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	music.volume_db=-36.
	add_child(music)
	var opts=OS.get_cmdline_user_args()
	automatic="--bot" in opts
	screenshots="--review" in opts
	prepare()
	state="title"
	update_view()
	if automatic:begin()
	if screenshots:review()
	if not has_method("draw_arena"):print("TRAVESÍA · ",end," m · sellos ",gates," · romeros ",foes.size())
	else:print("CENTRO · " if has_node("Centro") else "ARENA · ", "romeros ",foes.size())

func looping_motor(path):
	var stream=load(path) as AudioStreamWAV
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=roundi(stream.get_length()*stream.mix_rate)
	var player=AudioStreamPlayer.new()
	player.stream=stream
	player.volume_db=-36.
	add_child(player)
	return player

func solid(size_,col):
	var n=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=size_
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(col)
	mesh.material=mat
	n.mesh=mesh
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func part(parent,p,dims,col):
	var n=solid(dims,col)
	n.reparent(parent,false)
	n.position=p
	return n

func cache_box(i):
	var box=Node3D.new()
	add_child(box)
	if i==Arms.HEAD_PICKUP:
		part(box,Vector3(0,-.31,0),Vector3(.66,.055,.52),"31403b")
		for side_ in [-1,1]:
			part(box,Vector3(.30*side_,-.27,0),Vector3(.05,.05,.52),"6be388")
		var sprite=Sprite3D.new()
		box.add_child(sprite)
		sprite.texture=HEAD_ITEM
		sprite.position.y=.04
		sprite.pixel_size=.96/HEAD_ITEM.get_width()
		sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sprite.modulate=Color(1.35,1.35,1.35)
		return box
	var c=["e45348","fec459","48bfdb","6be388","dea364"][i]
	part(box,Vector3.ZERO,Vector3(.66,.36,.4),"2b2c3a")
	for j in [-1,1]:
		part(box,Vector3(.28*j,0,0),Vector3(.055,.4,.43),c)
		part(box,Vector3(0,j*.16,0),Vector3(.7,.032,.42),"8796a2")
		if i==0:
			part(box,Vector3(0,0,.22*j),Vector3(.23,.075,.025),c)
			part(box,Vector3(0,0,.22*j),Vector3(.075,.23,.025),c)
		else:
			for q in 4:part(box,Vector3(q*.095-.14,0,.22*j),Vector3(.052,.19,.02),c)
	return box

func s_game(m):return m*12./route.longitudinal
func at(m,x):
	return city.xyz(route.world(x*40,s_game(m)))
func heading(m):return route.direction(s_game(m))
func half(m):return route.limits(s_game(m)).y*.025
func forward(angle):return Vector3(sin(angle),0,-cos(angle))
func side(angle):return Vector3(cos(angle),0,sin(angle))

func audio(key,db=-6.,rate=1.):
	if muted or automatic or screenshots:return
	var pl=fx[channel]
	channel=(channel+1)%fx.size()
	pl.stream=voices[key]
	pl.volume_db=db
	pl.pitch_scale=rate
	pl.play()

func start_over():
	stage=0
	checkpoint=0.
	checkpoint_kills=0
	elapsed=0
	prepare()

func prepare():
	if lines:lines.reset()
	carnage.reset()
	rng.seed=377
	hp=100
	armour=25
	shells=16
	gun=1
	weapon={"gun":1,"ammo":16,"cool":0.,"shot":0.,"shots":0}
	Arms.init(weapon)
	cases.clear()
	previous_sound=[0,0.,0.]
	previous_head_left=Arms.BRUSH_LIFE
	previous_head_spares=0
	head_break_fx=0.
	previous_shaker_battery=Arms.SHAKER_BATTERY
	killed=checkpoint_kills
	s=checkpoint
	lateral=0.
	yaw=heading(s)
	pitch=0.
	rise=0.
	vz=0.
	speed=Vector3.ZERO
	cooldown=0.
	hurt=0.
	screen_damage.clear()
	flash=0.
	msg_time=0.
	pos=at(s,0)
	foes.clear()
	loot.clear()
	for b in projectiles:b.node.queue_free()
	projectiles.clear()
	enemy_sounds.clear()
	for entry in [[7.2,-1.7,0],[9.,1.95,1],[12.5,.4,3],[18.,-.9,9],[21.,1.4,7],[24.,-1.6,4]]:
		spawn(entry[0],entry[1],entry[2])
	var m=34.
	while m<end-17:
		var available=true
		for g in gates:
			if abs(m-g)<16:available=false
		if available:
			for i in range(2+int(m>420)+int(m>920)):
				spawn(m+i*2.,rng.randf_range(-1.95,1.95),rng.randi_range(0,11))
		m+=rng.randf_range(24.,38.)
	for j in 3:
		var g=gates[j]
		for i in range(4+j):spawn(g-4-i*1.65,(1 if i%2 else -1)*(1+i%3*.45),(9+i if i<3 and j==2 else (i+j*3)%9),j)
	for i in range(1,ceili(end/23.)):
		var kind=[1,0,1,2][i%4]
		if kind!=2 and i%12 not in [1,6]:continue
		var loc=i*23.
		if loc>checkpoint:loot.append({"s":loc,"x":1.55 if i%2 else -1.55,"kind":kind})
	# Rare mechanical spares, approximately every 150 metres of the route.
	for i in range(1,ceili(end/150.)+1):
		var loc=i*150.-45.
		if loc>checkpoint and loc<end-10.:
			loot.append({"s":loc,"x":-1.3 if i%2 else 1.3,"kind":Arms.HEAD_PICKUP})
	total=foes.size()
	make_gate()
	clear_input()
	update_view()

func spawn(m,x,kind,guardian=-1):
	if sin_npc:return
	if m<checkpoint:return
	var enemy={
		"id":foes.size(),"death":0,"s":m,"x":x,"k":kind,"life":Clan.HP[kind],"guard":guardian,
		"delay":.85+foes.size()%5*.32,"flash":0.,"cut":false,"phase":rng.randf()*6.,"active":false,
		"dead":0.,"base":x,"home_s":m,"patrol":foes.size()%4,"pause":0.,"last_seen":Vector2(x,m)
	}
	Behavior.init(enemy)
	foes.append(enemy)

func make_gate():
	if gate_node:gate_node.queue_free()
	gate_node=Node3D.new()
	add_child(gate_node)
	if stage>2:return
	var m=gates[stage]
	var w=half(m)
	gate_node.position=at(m,0)
	gate_node.rotation.y=-heading(m)
	for j in [-1,1]:
		part(gate_node,Vector3(j*(w-.12),1.91,0),Vector3(.3,3.82,.33),"282330")
		for i in range(6):
			part(gate_node,Vector3(j*(w-.12),.44+i*.61,0),Vector3(.32,.23,.35),COLORS[stage])
	for i in range(6):
		part(gate_node,Vector3(0,.27+i*.54,0),Vector3(w*2,.036,.035),COLORS[stage])
	var sigil=part(gate_node,Vector3(0,2,0),Vector3(.76,.76,.14),COLORS[stage])
	sigil.rotation.z=PI*.25
	part(gate_node,Vector3(0,2,.09),Vector3(.47,.47,.03),"241524").rotation.z=PI*.25
	for i in stage+1:part(gate_node,Vector3((i-stage*.5)*.117,2,.14),Vector3(.06,.31,.05),COLORS[stage])

func begin():
	state="play"
	if not touch and not automatic and not screenshots:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	say("ABRE LOS TRES SELLOS  ·  LLEGA A PLAZA DE ESPAÑA",3.)
func say(txt,duration=1.4):
	notice=txt
	msg_time=duration
func clear_input():
	reload_pressed=false
	firing=false
	jump=false
	pad_input.clear()
	map=false
	if is_instance_valid(brush_motor):brush_motor.stop()
	if is_instance_valid(shaker_motor):shaker_motor.stop()

func stop(mode):
	state=mode
	clear_input()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func selected_weapon():
	return gun

func request_weapon(desired):
	weapon.ammo=shells
	Arms.change(weapon,desired)
	gun=weapon.gun

func select_weapon(desired):
	if desired==selected_weapon():return
	if not Arms.available(desired,shells,arcade_mode):
		if desired==Arms.SHOTGUN:say("SIN CARTUCHOS")
		return
	request_weapon(desired)
	audio("recoge",-14.,.52)
	if desired==Arms.BRUSH and weapon.brush_left==0:say(head_break_message(),2.4)
	if desired==Arms.SHAKER and weapon.shaker_battery<Arms.SHAKER_COST:say("BATERÍA AGOTADA · DEJA REPOSAR",2.4)

func swap(direction=1):
	select_weapon(Arms.next_weapon(selected_weapon(),shells,direction))

func head_break_message():
	if weapon.brush_spares>0:return "CABEZAL ROTO · CAMBIA CON R" if not touch else "CABEZAL ROTO · PULSA CAMBIAR"
	return "CABEZAL ROTO · SIN RECAMBIO"

func request_reload():
	if tour:return
	if arcade_mode and selected_weapon()==Arms.DESBROZADORA:return
	if selected_weapon()==Arms.SHAKER:
		say("BATERÍA SE RECUPERA EN REPOSO",1.9)
		return
	if selected_weapon()==Arms.BRUSH:
		if weapon.stage_r==Arms.HEAD_SWAP:return
		if weapon.brush_left>0:
			say("EL CABEZAL TODAVÍA FUNCIONA",1.2)
			return
		if weapon.brush_spares==0:
			say(head_break_message(),2.2)
			return
	reload_pressed=true

func _input(e):
	if screenshots or automatic:return
	var pressed=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var tap=e is InputEventScreenTouch and e.pressed
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		if pad_input.layout(hud.size):jump=false
		if e is InputEventScreenTouch and e.canceled:
			if pad_input.fire_id==e.index:pad_input.shot=false
			if pad_input.jump_id==e.index:jump=false
			pad_input.release(e.index)
			return
	if tap:
		touch=true
		firing=false
	if state=="pause" and touch:
		if ((tap or click) and pad_input.menu_action(e.position)) or (pressed and e.keycode in [KEY_P,KEY_ESCAPE,KEY_ENTER]):
			clear_input()
			state="play"
		hud.queue_redraw()
		return
	if not sin_npc and state=="title" and has_method("draw_arena") and ((pressed and e.keycode==KEY_H) or ((tap or click) and e.position.y>hud.size.y*.91 and e.position.x>hud.size.x*.72)):
		get_tree().set_meta("map_selected",true)
		get_tree().change_scene_to_file("res://noche/arena.tscn" if has_node("Centro") else "res://noche/centro.tscn")
		return
	if not sin_npc and state=="title" and has_method("draw_arena") and ((pressed and e.keycode==KEY_C) or ((tap or click) and e.position.y>hud.size.y*.91 and e.position.x<hud.size.x*.37)):
		get_tree().change_scene_to_file("res://noche/noche.tscn")
		return
	if pressed and e.keycode==KEY_N:
		muted=not muted
		AudioServer.set_bus_mute(0,muted)
	if state!="play":
		if click or tap or (pressed and e.keycode in [KEY_ENTER,KEY_SPACE,KEY_ESCAPE,KEY_R]):
			if state=="dead" and get("beacon"):call("retry_mission")
			elif state=="won" or (state=="dead" and pressed and e.keycode==KEY_R):start_over()
			elif state=="dead":prepare()
			if state=="title" and touch:
				yaw=0. if has_method("compass") else heading(0)
				pitch=0.
			begin()
		return
	if pressed:
		match e.keycode:
			KEY_ESCAPE,KEY_P:stop("pause")
			KEY_SPACE:jump=true
			KEY_R:request_reload()
			KEY_Q:swap()
			KEY_1:select_weapon(Arms.SIDEARM)
			KEY_2:select_weapon(Arms.SHOTGUN)
			KEY_3:select_weapon(Arms.BRUSH)
			KEY_4:select_weapon(Arms.SHAKER)
			KEY_5:
				if weapon.get("owned",0)&16:select_weapon(Arms.RIFLE)
			KEY_M,KEY_TAB:map=not map
	if e is InputEventMouseMotion and not touch:
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			rotate_aim(e.relative*.00255)
	if e is InputEventMouseButton and not touch:
		if e.button_index==MOUSE_BUTTON_LEFT:
			firing=e.pressed
			if firing and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if e.pressed and e.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			swap(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
	if e is InputEventScreenTouch:
		if not e.pressed:
			pad_input.release(e.index)
			return
		match pad_input.press(e.index,e.position,map):
			"pause":stop("pause")
			"map":
				var opening=not map
				clear_input()
				map=opening
			"weapon":swap()
			"reload":request_reload()
			"jump":jump=true
			"level":pitch=0.
	elif e is InputEventScreenDrag:
		rotate_aim(pad_input.drag(e.index,e.position))

func rotate_aim(d):
	yaw=wrapf(yaw+d.x,-PI,PI)
	pitch=clampf(pitch-d.y,-1.19,1.19)

# Motion in world space with a sliding collision boundary along each street.
func closest(p,m):
	var best=INF
	var station=m
	for i in range(maxi(0,floori(m)-5),mini(trail.size()-1,ceili(m)+5)):
		var v=trail[i+1]-trail[i]
		var t=clampf((p-trail[i]).dot(v)/maxf(v.length_squared(),.001),0.,1.)
		var d=p.distance_squared_to(trail[i]+v*t)
		if d<best:
			station=i+t
			best=d
	return station

func sight(p,a,q,b):
	var n=ceili(absf(b-a)/1.15)
	if n<3:return true
	for i in range(1,n):
		var t=float(i)/n
		var x=lerpf(a,b,t)
		if p.lerp(q,t).distance_squared_to(at(x,0))>pow(half(x)+.3,2):return false
	return true

# Arcade en ordenador lo deja elegir.
func campo_vision()->float:return 68.
func wants_sprint():
	return state=="play" and not automatic and not map and (Input.is_key_pressed(KEY_SHIFT) or pad_input.sprinting())

func move_player(dt,v):
	var ground=rise<=.001
	speed=Walk.velocity(speed,v,yaw,ground,dt,wants_sprint())
	var previous=pos
	if ground and jump:
		vz=7.65
		audio("salto")
	jump=false
	vz-=21.5*dt
	rise+=vz*dt
	if rise<=0.:
		if vz< -4.:audio("paso",-6.)
		vz=0.
		rise=0.
	var next=pos+speed*dt
	var m=clampf(closest(next,s),0.,end)
	var limit=gates[stage]-.53 if stage<3 else end
	if m>limit:
		m=limit
		var f=forward(heading(m))
		speed-=f*maxf(0.,speed.dot(f))
	var normal=side(heading(m))
	var offset=normal.dot(next-at(m,0))
	var width=half(m)-.48
	lateral=clampf(offset,-width,width)
	if absf(offset)>width and speed.dot(normal)*offset>0:speed-=normal*speed.dot(normal)
	s=m
	# Only project back onto a wall when it is actually touched. Re-projecting
	# unconditionally loses longitudinal motion on the inside of a tight turn.
	pos=next
	if s>=limit or s<.001:pos=at(s,lateral)
	else:
		var center=at(s,0)
		pos=center+(pos-center).limit_length(width)
	if ground:steps+=previous.distance_to(pos)*Walk.STRIDE
	if s>end-.45 and stage==3:stop("won")

func hurt_player(amount,angle,shocked=false):
	if hurt>.16:return
	var soak=mini(armour,ceili(amount*.55))
	armour-=soak
	hp=maxi(0,hp-amount+soak)
	hurt=.41
	damage_feedback(amount-soak,soak,angle,shocked)
	if hp<=0:stop("dead")

func fire():
	if not Arms.consume(weapon):return
	shells=weapon.ammo
	if Arms.firearm(gun):audio("bomba" if gun==Arms.SHOTGUN else "pistola",-3.,rng.randf_range(.96,1.05))
	var rows=[]
	for e in foes:
		if e.life<=0 or abs(s-e.s)>43:continue
		var target=at(e.s,e.x)
		var delta=target-pos
		var dist=delta.dot(forward(yaw))
		if dist<=.08:continue
		var dx=delta.dot(side(yaw))
		var aim=1.48+rise+tan(pitch)*dist
		var radius=Clan.SIZE[e.k]+.025+minf(.58,dist*(.055 if touch else .015))
		if not Arms.target_in_range(gun,dist,dx,aim,radius,Clan.HEIGHT[e.k]):continue
		if not sight(pos,s,target,e.s):continue
		rows.append([dist,dx,aim,radius,Clan.HEIGHT[e.k],e])
	for h in Arms.trace(rows,weapon):
		var e=h[0]
		e.life-=h[1]
		e.flash=.24 if gun==Arms.SHAKER else .134
		e.cut=gun==Arms.BRUSH
		e.active=true
		marker=.15
		if e.life<=0:
			killed+=1
			if lines and not automatic and not screenshots:lines.combat()
			e.death=Arms.death_kind(gun,h)
			e.dead=.66
			Arms.mark_kill(weapon)
			var drop=Clan.loot_kind(e.k,travel_loot_rng)
			if drop>=0:loot.append({"s":e.s,"x":e.x,"kind":drop})
			audio("grito",-15.,Clan.VOICE[e.k])
		else:e.delay=maxf(.21,e.delay)

func combat(dt):
	time_since_cry+=dt
	for e in foes:
		if absf(e.s-s)>48.:continue
		Behavior.tick(e,dt)
		if e.life<=0:
			e.dead=maxf(0.,e.dead-dt)
			continue
		if stage<3 and e.s>gates[stage]+.12:continue
		var point=at(e.s,e.x)
		var delta=pos-point
		var distance=delta.length()
		var clear=distance<24. and sight(pos,s,point,e.s)
		if clear and not e.active and time_since_cry>2.7:
			audio("grito",-9.,Clan.VOICE[e.k])
			time_since_cry=0.
		e.active=clear or e.memory>0.
		var action=Behavior.attack(e,distance,clear,pos+Vector3.UP*(1.08+rise),dt)
		if action==2:course_attack(e,point,delta,distance,clear)
		if action==0:
			course_move(e,distance,clear,dt)
		else:
			Behavior.walk_cycle(e,0.)
	course_bolts(dt)
	if stage<3 and s>gates[stage]-27:
		var left=remaining()
		if left==0:
			checkpoint=gates[stage]+.6
			checkpoint_kills=killed
			stage+=1
			if lines and stage==3 and not automatic and not screenshots:lines.objective()
			say("SELLO ROTO   ·   "+("EVACUACIÓN ABIERTA" if stage==3 else "PUNTO DE CONTROL"),2.)
			hp=mini(100,hp+27)
			shells+=8
			audio("recoge")
			make_gate()

func course_attack(e,point,delta,distance,clear):
	var kind=Clan.projectile(e.k)
	if kind<0:
		if clear and distance<1.78 and rise<1.10:
			hurt_player(Clan.BITE[e.k],atan2(-delta.x,delta.z))
	elif projectiles.size()<Clan.BOLT_CAP:
		var bolt=Clan.aimed_shot(e,point)
		bolt.m=e.s
		bolt.node=Clan.icon()
		add_child(bolt.node)
		projectiles.append(bolt)
	else:
		e.release=0.
		e.delay=.27

func course_move(e,distance,clear,dt):
	var coords=Vector2(e.x,e.s)
	var walk=Vector2.ZERO
	if clear and (e.k!=Clan.HORSE or distance<=6.):
		e.memory=2.7
		e.last_seen=Vector2(lateral,s)
		var ahead=coords.direction_to(e.last_seen)
		if e.maneuver<=0.:
			e.turn=-e.turn
			e.maneuver=1.05+.19*(e.id%5)
		var response=Behavior.velocity(e,distance)
		var flank=ahead.orthogonal()
		walk=ahead*response.x+flank*response.y
		var probe=coords+walk
		if absf(probe.x)>half(clampf(probe.y,0.,end))-.65:
			walk=ahead*response.x-flank*response.y
	elif not clear and e.memory>0. and coords.distance_to(e.last_seen)>.65:
		walk=coords.direction_to(e.last_seen)*.86
	else:
		e.pause=maxf(0.,e.pause-dt)
		var patrols=[Vector2(1.5,2.4),Vector2(-1.4,3.8),Vector2(-1.6,-1.7),Vector2(1.2,-3.3)]
		var point=Vector2(e.base,e.home_s)+patrols[e.patrol]
		point.y=clampf(point.y,0.,end if stage>=3 else maxf(0.,gates[stage]-.2))
		point.x=clampf(point.x,.60-half(point.y),half(point.y)-.60)
		if e.pause<=0.:
			if coords.distance_to(point)>.4:
				walk=coords.direction_to(point)*.63
			else:
				e.patrol=(e.patrol+1)%patrols.size()
				e.pause=.39+.14*(e.id%4)
	var new_pos=coords+walk.limit_length(1.)*Clan.speed(e)*dt*.89
	var boundary=end if stage>=3 else maxf(e.s,gates[stage]-.15)
	e.s=clampf(new_pos.y,0.,boundary)
	e.x=clampf(new_pos.x,.53-half(e.s),half(e.s)-.53)
	Behavior.walk_cycle(e,coords.distance_to(Vector2(e.x,e.s)))

func course_bolts(dt):
	for shot in projectiles.duplicate():
		shot.v.y-=shot.g*dt
		var next=shot.p+shot.v*dt
		shot.life-=dt
		var ground=Vector3(next.x,0.,next.z)
		shot.m=closest(ground,shot.m)
		if next.y<.10 or ground.distance_to(at(shot.m,0))>half(shot.m):
			shot.life=0.
		elif shot.life>0.:
			var chest=pos+Vector3.UP*(1.08+rise)
			var contact=Geometry3D.get_closest_point_to_segment(chest,shot.p,next)
			if chest.distance_to(contact)<Clan.hit_radius(shot.kind) and sight(chest,s,contact,shot.m):
				hurt_player(Clan.PROJECTILE_DAMAGE[shot.kind],atan2(-shot.v.x,shot.v.z),shot.kind==Clan.DESCARGA)
				shot.life=0.
		if shot.life<=0.:
			shot.node.queue_free()
			projectiles.erase(shot)
		else:
			shot.p=next
			Clan.animate(shot.node,shot,camera,clock)

func remaining():
	var n=0
	for e in foes:
		if e.guard==stage and e.life>0:n+=1
	return n

func supplies():
	for box in pickups:box.visible=false
	for item in loot.duplicate():
		if absf(s-item.s)>32:continue
		var p=at(item.s,item.x)
		if p.distance_to(pos)<1.17 and rise<.92 and not (item.kind==0 and hp>=100):
			var collected=true
			match item.kind:
				0:hp=mini(100,hp+32)
				1:
					collected=shells<88
					shells=mini(88,shells+9)
				2:armour=mini(100,armour+30)
				Arms.HEAD_PICKUP:collected=Arms.collect_head(weapon)
			if collected:
				say(["BOTIQUÍN   +32","CARTUCHOS   +9","BLINDAJE   +30","CABEZAL DE REPUESTO +1"][item.kind])
				audio("recoge")
				loot.erase(item)
				continue
		var box=pickups[item.kind]
		if not box.visible or p.distance_to(pos)<box.position.distance_to(pos):
			box.visible=true
			box.position=p+Vector3.UP*(.33+.073*sin(4*clock))
			box.rotation.y=clock*1.66

func damage_feedback(damage:int,armour_loss:int,angle:float,shocked=false):
	if automatic:return
	screen_damage.impact(damage,armour_loss,angle,yaw,shocked)
	if shocked:audio("descarga",-7.,.69)
	audio("herida",-9. if damage+armour_loss<12 else -5.)

func update_view():
	if arcade_mode and state=="play":
		var confirmacion=feedback_arcade.observar(weapon,clock)
		if confirmacion>0 and voices.has("confirmacion_"+str(confirmacion)):
			audio("confirmacion_"+str(confirmacion),-8. if confirmacion==3 else -12.,feedback_arcade.tono())
	var vert=hud.size.y>hud.size.x
	if touch:
		# Keep the reticle aligned with the shot. Recoil animates the weapon only.
		camera.fov=(104 if arcade_mode else 96) if vert else 68
		camera.position=pos+Vector3.UP*(weapon.get("arcade_eye",1.48)+rise)
		var partida=get("sim")
		var retro=partida.retroceso_historia if partida and partida.es_historia() else 0.
		camera.rotation=Vector3(pitch+retro,-yaw,0)
	else:
		camera.fov=86 if vert else campo_vision()
		camera.position=pos+Vector3.UP*(weapon.get("arcade_eye",1.48)+rise+.019*sin(steps*2.)*minf(1.,speed.length()/Walk.FORWARD))
		var retro=flash*.33 if Arms.firearm(gun) else 0.
		var partida=get("sim")
		if partida and partida.es_historia():retro=partida.retroceso_historia
		camera.rotation=Vector3(pitch+retro,-yaw,0.)
	if arcade_mode:
		if weapon.get("arcade_ads",false):camera.fov=52.*campo_vision()/68. if not vert else 70.
		var roll:float=weapon.get("arcade_roll",0.)
		if roll>0.:camera.rotation.z=sin(PI*roll/.32)*weapon.get("arcade_roll_sign",0.)*.28
	var n=0
	for item in city.fires:
		if item[0].distance_squared_to(pos)>60*60:continue
		if n>=burn.size():break
		var node=burn[n]
		node.visible=true
		node.position=item[0]+Vector3.UP*(item[1]*.83-.05)
		node.scale=Vector3(item[1]*.83,item[1]*1.66,1)
		n+=1
	for j in range(n,burn.size()):burn[j].visible=false
	n=0
	# En las tomas de cámara los demonios se dibujan para ella, no para ti.
	var desde:Vector3=camera.global_position if arcade_mode and get("sim") and get("sim").arcade and get("sim").arcade.toma() else pos
	for e in foes:
		if e.get("arcade_held",false):continue
		if (not e.has("p") and abs(e.s-s)>54) or (e.life<=0 and e.dead<=0):continue
		var p=(Suave.punto(e) if arcade_mode else e.p) if e.has("p") else at(e.s,e.x)
		if arcade_mode and e.life<=0:get("sim").arcade.demonios.registrar_muerte(e)
		if not automatic and (e.life<=0 or pos.distance_squared_to(p)<45*45):carnage.impact(self,e,p)
		if arcade_mode and e.life<=0 and e.get("arcade_muerte_registrada",false):continue
		var brutal=arcade_mode and e.has("brutal") and get("sim").arcade.demonios.manifest.has(e.brutal)
		if e.has("mordisco") or e.has("reparto") or (e.life<=0 and not brutal) or n>=sprites.size():continue
		var pose=Behavior.pose(e)
		enemy_attack_sound(e,p,pose)
		var pair=sprites[n]
		var sp=pair[0]
		# Reduce close-up occlusion per viewer, keeping the sprite anchored at its feet.
		var distance=Vector2(p.x-pos.x,p.z-pos.z).length()
		var visual_scale=lerpf(.9,1.,smoothstep(1.5,4.5,distance))
		if e.get("jefe_arcade",false) and not brutal:visual_scale*=float(e.brutal_altura)/Clan.display_height(e.k)
		var h=Clan.display_height(e.k)*visual_scale
		sp.visible=true
		if brutal:
			var demonios=get("sim").arcade.demonios
			if demonios.dibujar(sp,e,desde,clock):
				if e.flash>0. and e.life>0:
					var retro_visual=clampf(e.flash/.12,0.,1.)
					sp.position+=(p-pos).normalized()*.075*retro_visual
				sp.modulate=paleta_arcade.enemigo(e) if paleta_arcade.activo or e.get("municion_arcade",false) else (Color(1.6,1.08,.91) if e.flash>0. and e.life>0 else (Color(1.16,.83,.68) if e.get("jefe_arcade",false) else Color.WHITE))
				pair[2].hide()
				pair[1].visible=e.life>0 and not e.has("colgado")
				pair[1].position=p+Vector3.UP*(.048-e.get("brutal_flota",0.))
				pair[1].scale=Vector3(e.brutal_radio*2.,1.,e.brutal_radio*1.3)
				n+=1
				continue
			sp.hide();pair[1].hide();pair[2].hide()
			continue
		sp.offset=Vector2.ZERO
		Clan.dress(sp,e.k,sin(e.phase)>0.,pose,e.phase,visual_scale)
		var stride=absf(sin(e.phase)) if e.stride>.001 else 0.
		sp.position=p+Vector3.UP*(h*.5+(.082 if e.k==3 else .032)*stride)
		if e.k>=9 and stride>0.:sp.position+=side(yaw)*sin(e.phase*.5)*.045
		sp.modulate=Color("fff3e5")
		if e.flash>0.:sp.modulate=Color(1.95,1.13,.91)
		elif e.release>0. and e.k==Clan.RESCUE:sp.modulate=Color(1.,1.54,1.95)
		elif e.charge>0. and e.k==Clan.RESCUE:sp.modulate=Color(.91,1.25,1.42)
		elif e.get("elite_arcade",false):sp.modulate=Color(1.65,.78,1.40)
		elif e.get("jefe_arcade",false):sp.modulate=Color(1.30,.84,.62)
		elif pose==Clan.Pose.FIRE:sp.modulate=Color(1.44,1.26,.94)
		elif arcade_mode and paleta_arcade.activo:sp.modulate=paleta_arcade.NORMAL
		if arcade_mode:preload("res://noche/arcade/bordes.gd").sprite(sp)
		Clan.equipment(pair[2],e,p,yaw,clock,visual_scale)
		pair[1].position=p+Vector3.UP*.048
		pair[1].visible=e.k!=Clan.BIRD
		pair[1].rotation.y=-yaw
		pair[1].scale=Vector3(1.09*visual_scale,1.,.65*visual_scale)
		n+=1
	for j in range(n,sprites.size()):
		sprites[j][0].visible=false
		sprites[j][1].visible=false
		sprites[j][2].visible=false
	if sombras_arcade:actualizar_sombras_arcade(n)
	if state=="play":carnage.advance(minf(get_process_delta_time(),.05),self)
	hud.queue_redraw()

# Un único cilindro y material transparente para la piscina Arcade.
# El orden de combinación no altera estas sombras del mismo color.
func preparar_sombras_arcade():
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(.037,.021,.051,.77)
	var disc=CylinderMesh.new()
	disc.material=mat
	disc.height=.01
	disc.radial_segments=18
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=disc
	mm.instance_count=45 if has_node("Centro") else 40
	mm.visible_instance_count=0
	sombras_arcade=MultiMeshInstance3D.new()
	sombras_arcade.name="SombrasEnemigosArcade"
	sombras_arcade.multimesh=mm
	sombras_arcade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sombras_arcade)

func actualizar_sombras_arcade(n:int):
	var mm=sombras_arcade.multimesh
	var indice=0
	for j in n:
		var sombra:Node3D=sprites[j][1]
		if not sombra.visible:continue
		mm.set_instance_transform(indice,sombra.transform)
		indice+=1
	mm.visible_instance_count=indice

func enemy_attack_sound(e,point,pose):
	var cue=Clan.Pose.FIRE if e.release>0. else pose
	if cue not in [Clan.Pose.FIRE,Clan.Pose.MAG_OUT,Clan.Pose.MAG_IN]:
		enemy_sounds.erase(e.id)
		return
	if enemy_sounds.get(e.id)==cue:return
	enemy_sounds[e.id]=cue
	var distance=pos.distance_to(point)
	if distance>24.:return
	var volume=-7.-distance*.45
	if arcade_mode and e.get("brutal","") in ["romero","romera","cofrade","caballo","paloma"] and cue==Clan.Pose.FIRE:
		audio("bomba",volume-3.,{"romero":.82,"romera":.99,"cofrade":.70,"caballo":.62,"paloma":1.35}.get(e.brutal,.9))
		return
	match Clan.projectile(e.k):
		Clan.BALA:
			match cue:
				Clan.Pose.MAG_OUT:audio("cargador",volume-3.,.85)
				Clan.Pose.MAG_IN:audio("cerrojo",volume-2.,1.05)
				_:audio("pistola",volume,.87)
		Clan.DESCARGA:audio("descarga",volume)
		Clan.RAMO,Clan.MEDALLA:audio("salto",volume-7.,.84)
		_:audio("grito",volume-4.,.54)

func _process(delta):
	fit_window()
	if screenshots:return
	var dt=minf(delta,.05)
	clock+=dt
	if lines and not arcade_mode:lines.advance(dt,state=="play" and not muted and not automatic and not map and hp>0)
	screen_damage.advance(dt)
	if state=="play":
		var times=90 if automatic else 1
		for i in times:
			if state!="play":break
			game_tick(1./60 if automatic else dt)
		update_view()
	elif state=="title":
		yaw=heading(0)+.07*sin(clock*.46)
		pitch=.01
		update_view()
	else:hud.queue_redraw()
	update_music(dt)
	update_tool_motors(dt)
	if automatic and (state!="play" or elapsed>360.):
		print("RESULTADO ",state," · ",s," m · ",stage," sellos · ",hp," vida · ",killed," bajas · ",elapsed," s")
		get_tree().quit(0 if state=="won" else 1)

func game_tick(dt):
	elapsed+=dt
	marker=maxf(0,marker-dt)
	hurt=maxf(0,hurt-dt)
	msg_time=maxf(0,msg_time-dt)
	var v=pad_input.stick
	if automatic:
		v=bot()
	else:
		v+=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
		yaw+=dt*2.65*(float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT)))
	move_player(dt,v.limit_length(1))
	weapon.ammo=shells
	var ready=Arms.step(weapon,dt,gun,firing or pad_input.firing_now() or Input.is_key_pressed(KEY_CTRL),reload_pressed)
	reload_pressed=false
	gun=weapon.gun
	if ready:fire()
	flash=weapon.shot
	cooldown=weapon.cool
	mechanism()
	combat(dt)
	supplies()

func bot():
	var aim=at(minf(end,s+3.3),0)-pos
	for supply in loot:
		if supply.kind==Arms.HEAD_PICKUP:continue
		if supply.s>s+.15 and supply.s<s+8. and (supply.kind!=0 or hp<100):
			aim=at(supply.s,supply.x)-pos
			break
	var nearest=16.
	firing=false
	for e in foes:
		if e.life<=0 or absf(e.s-s)>16.:continue
		var v=at(e.s,e.x)-pos
		if v.length()<nearest and sight(pos,s,pos+v,e.s):
			nearest=v.length()
			aim=v
			firing=true
	yaw=atan2(aim.x,-aim.z)
	pitch=0
	if firing and shells>0 and gun==Arms.SIDEARM:select_weapon(Arms.SHOTGUN)
	for shot in projectiles:
		if shot.node.position.distance_to(pos)<3.45:jump=true
	return Vector2.ZERO if firing else Vector2.UP

const TITLE=preload("res://noche/titulo.png")
const GOLD=Color("ffcc70")
const IVORY=Color("fff1d2")
const RED=Color("ff6641")
const CYAN=Color("75e3d8")
const HEAD_GREEN=Color("6be388")
const INK=Color("130f19")
func txt(t,x,y,size_,tint=IVORY):
	t=Idioma.t(str(t))
	var length=hud_font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x
	var base=Vector2(roundf(x-length*.5),roundf(y))
	hud.draw_string_outline(hud_font,base,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,4,Color("100c18"))
	hud.draw_string(hud_font,base,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,tint)

func bar(x,y,w,h,tint):
	hud.draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),tint)

func diamond(p,r,c):
	var pts=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r])
	hud.draw_colored_polygon(pts,c)

func draw_settings(cx,cy):
	var menu=pad_input.menu
	hud.draw_rect(Rect2(Vector2.ZERO,hud.size),Color(.035,.02,.055,.78))
	bar(cx-223,cy-195,446,388,Color("221c25"))
	bar(cx-223,cy-195,446,3,GOLD)
	txt("PAUSA",cx,cy-153,28,GOLD)
	txt("SENSIBILIDAD DE LA CÁMARA",cx,cy-119,16)
	for i in 2:
		var row=menu[str(i)+"-"].get_center().y+7.
		txt(["Giro horizontal","Giro vertical"][i],cx-109,row,19)
		txt("%d %%"%roundi(100*pad_input.GAIN[pad_input.sensitivity[i]]),cx+106,row,18,GOLD)
		for sign_ in ["-","+"]:
			var rect=menu[str(i)+sign_]
			hud.draw_rect(rect,Color("49323a"))
			hud.draw_rect(rect,Color("a67251"),false,2.)
			txt(sign_,rect.get_center().x,row+2,26)
	var invert_y=menu.invert.get_center().y+7.
	txt("Invertir eje vertical",cx-109,invert_y,18)
	hud.draw_rect(menu.invert,Color("49323a"))
	txt("SÍ" if pad_input.invert else "NO",cx+107,invert_y,20,GOLD)
	if arcade_mode and menu.has("assist"):
		var ar:Rect2=menu.assist
		txt("Ayuda de apuntado",cx-109,ar.get_center().y+7.,18)
		hud.draw_rect(ar,Color("49323a"))
		txt("SÍ" if pad_input.ayuda_apuntado else "NO",ar.get_center().x,ar.get_center().y+7.,20,GOLD)
	hud.draw_rect(menu.resume,Color("913125"))
	hud.draw_rect(menu.resume,GOLD,false,2.)
	txt("CONTINUAR",cx,cy+149,20)
	if arcade_mode:
		txt("Joystick izquierdo · arrastra a la derecha para mirar",cx,cy+220,16,GOLD)
		txt("Mantén FUEGO · toca ARMA para cambiar",cx,cy+244,15)
	else:
		txt("Toca la brújula para nivelar la vista",cx,cy+220,17,GOLD)
		txt("Cambia de arma en la barra inferior",cx,cy+244,16)

func draw_pad():
	var d=pad_input
	if not tour:
		var reload_rect=d.buttons.reload
		var reload_tint=GOLD
		var reload_label="RECARGA"
		if gun==Arms.BRUSH:
			if weapon.stage_r==Arms.HEAD_SWAP:
				reload_label="CAMBIANDO"
				reload_tint=HEAD_GREEN
			elif weapon.brush_left>0:
				reload_label="CABEZAL %d/10"%weapon.brush_left
				reload_tint=Color("8c7c75")
			elif weapon.brush_spares>0:
				reload_label="CAMBIAR"
				reload_tint=HEAD_GREEN
			else:
				reload_label="SIN RECAMBIO"
				reload_tint=RED
		elif gun==Arms.SHAKER:
			reload_label="BATERÍA %d%%"%floori(weapon.shaker_battery)
			reload_tint=CYAN if weapon.shaker_battery>=Arms.SHAKER_COST else RED
		hud.draw_rect(reload_rect,Color(.08,.046,.09,.75))
		hud.draw_rect(reload_rect,reload_tint,false,1.)
		var mid_r=reload_rect.get_center()
		txt(reload_label,mid_r.x,mid_r.y+5,13,reload_tint)
	for key in ["map","pause"]:
		var rect=d.buttons[key]
		hud.draw_rect(rect,Color(.06,.03,.08,.68))
		hud.draw_rect(rect,Color(.84,.59,.36,.65),false,1.)
		var mid=rect.get_center()
		if key=="map":txt("TABLA" if get("pvp") else "MAPA",mid.x,mid.y+6,16,GOLD)
		else:
			for x in [-8,3]:bar(mid.x+x,mid.y-10,5,20,IVORY)
	hud.draw_arc(d.buttons.level.get_center(),20,0,TAU,32,GOLD,1.5)
	var start=d.origin if d.move_id!=-1 else d.centers.move
	var r=d.radii.move
	hud.draw_circle(start,r,Color(.05,.04,.09,.38))
	hud.draw_arc(start,r,0,TAU,48,GOLD if d.sprinting() else Color(.85,.85,.85,.48),2.)
	hud.draw_circle(start+d.stick*r*.71,r*.43,Color(.96,.87,.71,.49))
	for key in ["fire","jump"]:
		if tour and key=="fire":continue
		var p=d.centers[key]
		var rad=d.radii[key]
		var active=d.fire_id>=0 if key=="fire" else d.jump_id>=0
		var tint=Color(.51,.11,.08,.56) if key=="fire" else Color(.05,.04,.09,.58)
		hud.draw_circle(p,rad,Color(.85,.33,.15,.78) if active else tint)
		hud.draw_arc(p,rad,0,TAU,48,IVORY if active else (RED if key=="fire" else GOLD),2.)
		var fire_label="FUEGO"
		if gun==Arms.BRUSH:fire_label="ROTO" if weapon.brush_left==0 else "CORTAR"
		elif gun==Arms.SHAKER:fire_label="VAREAR" if weapon.shaker_battery>=Arms.SHAKER_COST or Arms.shaking(weapon) else "VACÍA"
		txt(fire_label if key=="fire" else "SALTO",p.x,p.y+5,15)

func update_music(dt,other_music=false,reading=false):
	# Dirección sonora sin banda sonora. No tocar el bus Master, que
	# comparten las voces, los efectos y las fuentes de ambiente.
	if music.stream==null or not preload("res://noche/ambiente/config_audio.gd").MUSICA:
		if music.playing:music.stop()
		music.stream_paused=false
		return
	if other_music:
		if music.playing:music.stop()
		music.volume_db=-36.
		return
	if state!="play" or muted or automatic or screenshots:
		if music.playing and not music.stream_paused:music.stream_paused=true
		return
	if music.stream_paused:music.stream_paused=false
	if not music.playing:music.play()
	var quiet=map or reading or (lines and lines.player.playing)
	music.volume_db=move_toward(music.volume_db,-28. if quiet else -20.,dt*(32. if quiet else 9.))

func update_tool_motors(dt):
	head_break_fx=maxf(0.,head_break_fx-dt)
	var audible=state=="play" and hp>0 and not muted and not automatic and not screenshots and not map
	motor_ramp(brush_motor,audible and Arms.cutting(weapon),-8.,.72,dt)
	motor_ramp(shaker_motor,audible and ((Arms.shaking(weapon) and not arcade_mode) or Arms.desbrozando(weapon)),-10.,.82,dt)

func motor_ramp(motor,active,volume,start_pitch,dt):
	if active:
		if not motor.playing:
			motor.volume_db=-28.
			motor.pitch_scale=start_pitch
			motor.play()
		motor.volume_db=move_toward(motor.volume_db,volume,dt*85.)
		motor.pitch_scale=move_toward(motor.pitch_scale,1.,dt*1.7)
	elif motor.playing:
		motor.volume_db=move_toward(motor.volume_db,-36.,dt*100.)
		motor.pitch_scale=move_toward(motor.pitch_scale,start_pitch*.94,dt*1.7)
		if motor.volume_db<=-36.:motor.stop()

func mechanism():
	var r=weapon.stage_r
	var progress=weapon.progress
	var old=previous_sound[1] if r==previous_sound[0] and progress>=previous_sound[1] else 0.
	var spare_gained=weapon.brush_spares>previous_head_spares
	if previous_head_left>0 and weapon.brush_left==0:
		head_break_fx=.32
		audio("cabezal_roto",-3.)
		say(head_break_message(),3.)
	elif previous_head_left>2 and weapon.brush_left>0 and weapon.brush_left<=2:
		say("CABEZAL DESGASTADO",1.75)
	elif previous_head_left==0 and weapon.brush_left>0 and (r==Arms.HEAD_SWAP or previous_sound[0]==Arms.HEAD_SWAP):
		say("CABEZAL NUEVO",1.5)
	previous_head_left=weapon.brush_left
	previous_head_spares=weapon.brush_spares
	if previous_shaker_battery>=Arms.SHAKER_COST and weapon.shaker_battery<Arms.SHAKER_COST:
		say("BATERÍA AGOTADA · DEJA REPOSAR",2.4)
	elif previous_shaker_battery>20. and weapon.shaker_battery<=20.:
		say("BATERÍA BAJA",1.5)
	elif gun==Arms.SHAKER and previous_shaker_battery<Arms.SHAKER_COST and weapon.shaker_battery>=Arms.SHAKER_COST:
		say("VAREADOR LISTO",1.4)
	elif gun==Arms.SHAKER and previous_shaker_battery<Arms.SHAKER_BATTERY and weapon.shaker_battery>=Arms.SHAKER_BATTERY:
		say("BATERÍA CARGADA",1.4)
	previous_shaker_battery=weapon.shaker_battery
	if r==Arms.MAG:
		if old<.13 and progress>=.13:audio("cargador",-9.,.79)
		if old<.64 and progress>=.64:audio("cargador",-5.,1.16)
		if weapon.dry and old<.78 and progress>=.78:audio("cerrojo",-6.)
	elif r==Arms.INSERT and old<.195 and progress>=.195:audio("cartucho",-6.,.94+(weapon.tube%3)*.06)
	elif r==Arms.CLOSE and previous_sound[0]!=r:audio("cerrojo",-8.,.78)
	elif r==Arms.HEAD_SWAP:
		if previous_sound[0]!=r:audio("cerrojo",-8.,.60)
		if old<Arms.HEAD_MOUNT_AT and progress>=Arms.HEAD_MOUNT_AT:audio("cargador",-5.,.66)
	var at=.45 if gun in [Arms.SHOTGUN,Arms.RIFLE] else .142
	if Arms.firearm(gun) and previous_sound[2]>at and cooldown<=at and weapon.swap_time==0.:
		cases.append([clock,gun])
		if gun in [Arms.SHOTGUN,Arms.RIFLE]:audio("cerrojo",-8.,.81)
	previous_sound=[r,progress,cooldown]
	while not cases.is_empty() and clock-cases[0][0]>.37:
		var spent=cases.pop_front()
		audio("laton",-20. if spent[1] else -16.,.78 if spent[1] else 1.18)
	return spare_gained

var lighter:Texture2D
var mauser:Texture2D

func draw_lighter(w,h,y):
	if not lighter:lighter=load("res://noche/zippo.png")
	var u=minf(w,h)
	var size_=u*.375
	var at=Vector2(w*.655-size_*.27+sin(steps*.5)*3.,y-size_*.85+absf(sin(steps))*4.)
	hud.draw_texture_rect(lighter,Rect2(at,Vector2.ONE*size_),false)
	var wick=at+Vector2(.27,.078)*size_
	var f=floorf(clock*18.)
	var unit=size_/100.
	for i in 6:
		hud.draw_circle(wick-Vector2(0,8*unit),(30-i*4)*unit,Color(1.,.4,.045,.045))
	for i in 19:
		var t=i/19.
		var x=wick.x+sin(t*3.+f*.62)*t*t*3.*unit
		var r=unit*(1.-t)*(.52+sin(t*PI)*.87)*5.
		var py=wick.y-i*unit*(1.+.09*cos(f))
		bar(x-r,py,r*2.,unit+1.,Color("ff791b"))
		if i<14:bar(x-r*.65,py,r*1.3,unit+1.,Color("ffef95") if i>2 else Color("8baeff"))

func draw_mauser(w,h,y):
	if not mauser:mauser=load("res://noche/mauser.png")
	var u=minf(w,h)
	var span=minf(u*.71,w*.89)
	var size_=Vector2(span,span*mauser.get_height()/mauser.get_width())
	var elapsed=Arms.RATE[Arms.RIFLE]-cooldown
	var cycle=sin(PI*clampf((elapsed-.19)/.58,0.,1.)) if weapon.shots>0 and weapon.swap_time<=0. else 0.
	var load_=sin(PI*weapon.progress/Arms.TIMES[Arms.MAG]) if weapon.stage_r==Arms.MAG else 0.
	var shift=sin(PI*weapon.swap_time/.21) if weapon.swap_time>0 else 0.
	var at=Vector2(w*.5-span*.285+cos(steps)*3.,y-size_.y+absf(sin(steps))*4.)
	at+=Vector2(flash*.24,flash*.47+cycle*.046+load_*.195+shift*.3)*u
	if flash>.04:
		var tip=at+size_*Vector2(.32,.05)
		for j in 9:
			var dir=Vector2.UP.rotated(j*TAU/9.)
			hud.draw_colored_polygon(PackedVector2Array([tip-dir.orthogonal()*u*.021,tip+dir*u*(.064+.046*sin(j*4.)),tip+dir.orthogonal()*u*.021]),Color("ffb237"))
		hud.draw_circle(tip,u*.042,IVORY)
	# Isolate the handle so it can lift and travel back with the bolt.
	var pixels=Vector2(mauser.get_size())
	for rect in [Rect2(0,0,.701,1),Rect2(.701,.55,.299,.45)]:
		hud.draw_texture_rect_region(mauser,Rect2(at+rect.position*size_,rect.size*size_),Rect2(rect.position*pixels,rect.size*pixels))
	var lift=maxf(cycle,load_)
	var pivot=Vector2(.701,.49)
	hud.draw_set_transform(at+size_*(pivot+Vector2(.048,.074)*lift*lift),-.78*lift)
	hud.draw_texture_rect_region(mauser,Rect2(Vector2(0,-.49)*size_,Vector2(.299,.55)*size_),Rect2(Vector2(.701,0)*pixels,Vector2(.299,.55)*pixels))
	hud.draw_set_transform(Vector2.ZERO)

func _pintar_arma_suave():
	if arcade_mode and vista_brutal and state=="play" and vista_suave_medidas.z>0.:
		vista_suave.material.set_shader_parameter("suavizado_borde",preload("res://noche/arcade/bordes.gd").intensidad)
		vista_brutal.dibujar(vista_suave,weapon,gun,vista_suave_medidas.x,vista_suave_medidas.y,vista_suave_medidas.z,clock,steps,speed.length(),touch)

func draw_gun(w,h,y):
	if arcade_mode and has_method("remate_tercera_activo") and call("remate_tercera_activo"):
		if vista_suave:vista_suave.hide();vista_suave_medidas=Vector3.ZERO
		return
	if arcade_mode and vista_suave and vista_brutal and vista_brutal.disponible(Arms.displayed(weapon,gun)):
		vista_suave_medidas=Vector3(w,h,y)
		vista_suave.show();vista_suave.queue_redraw()
		return
	if arcade_mode and vista_brutal and vista_brutal.dibujar(hud,weapon,gun,w,h,y,clock,steps,speed.length(),touch):return
	# La representación del equipo es una malla 3D junto a la cámara.
	if is_instance_valid(vista_armas):return
	if pos.y<-.01 and has_node("Centro"):
		draw_lighter(w,h,y)
		return
	var showing=Arms.displayed(weapon,gun)
	if arcade_mode and showing>=Arms.COUNT:return
	if showing==Arms.RIFLE:
		draw_mauser(w,h,y)
		return
	var k=Arms.frame(weapon,showing,clock)
	if k<0:return
	var u=minf(w,h)
	var size_=minf(u*.00364,w/319.)
	if showing==Arms.BRUSH:size_*=.88 if w<h else .70
	elif showing==Arms.SHAKER:size_*=.94 if w<h else .77
	var bob=clampf(speed.length()/Walk.FORWARD,0.,1.)
	var bottom=y+1.+bob*absf(sin(steps))*5.
	if weapon.swap_time>0:bottom+=sin(PI*weapon.swap_time/.21)*u*.32
	if showing==Arms.BRUSH and weapon.stage_r==Arms.HEAD_SWAP:
		bottom+=sin(PI*weapon.progress/Arms.TIMES[Arms.HEAD_SWAP])*u*.43
	var left=w*.5-160.*size_+bob*cos(steps)*5.
	# Leave the firing wrist clear of the right-side touch buttons in portrait.
	var pistol_offset=44.*size_ if touch and w<h else 0.
	if showing==Arms.SIDEARM:left-=pistol_offset
	elif showing==Arms.SHAKER:left+=u*(.04 if w<h else .095)
	if showing==Arms.BRUSH and Arms.cutting(weapon):
		left+=sin(clock*85.)*size_*1.1
		bottom+=cos(clock*103.)*size_*.9
	elif showing==Arms.BRUSH and head_break_fx>0.:
		left+=sin(head_break_fx*88.)*size_*4.*head_break_fx/.32
		bottom+=absf(cos(head_break_fx*88.))*size_*5.*head_break_fx/.32
	elif showing==Arms.SHAKER and Arms.shaking(weapon):
		left+=sin(clock*96.)*size_*.9
		bottom+=cos(clock*73.)*size_*.7
	var at=(Vector2(left,bottom-176.*size_)+screen_damage.weapon_offset(u)).round()
	if Arms.firearm(gun) and flash>.064:bar(0,0,w,h,Color(1.,.51,.19,flash*.79))
	var destination=Rect2(at,Vector2(320,176)*size_)
	if showing==Arms.BRUSH:
		hud.draw_texture_rect_region(BRUSH_HANDS,destination,Rect2(k*320,0,320,176))
		if Arms.cutting(weapon) and marker>0.:
			draw_tool_spray(at+Vector2(158.,45.)*size_,size_,28)
		elif head_break_fx>0. and weapon.brush_left==0:
			draw_head_shards(at+Vector2(158.,45.)*size_,size_)
	elif showing==Arms.SHAKER:
		hud.draw_texture_rect_region(SHAKER_HANDS,destination,Rect2(k*320,0,320,176))
		if Arms.shaking(weapon) and marker>0.:
			draw_tool_spray(at+Vector2(173.,23.)*size_,size_,12)
	else:
		if not hands:hands=load("res://noche/arsenal.png")
		hud.draw_texture_rect_region(hands,destination,Rect2((k%6)*320,(k/6)*176,320,176))
	for spent in cases:
		var t=(clock-spent[0])/.37
		if t<0 or t>1:continue
		var shell=spent[1]==1
		var start=Vector2(-.18*u,-.22*u) if shell else Vector2(66.*size_-pistol_offset,-87.*size_)
		var xy=Vector2(w*.5,y)+start+u*Vector2(.48*t,.91*t*t-.69*t)
		hud.draw_set_transform(xy,t*13.,Vector2.ONE*size_)
		bar(-5,-2,10,5,INK)
		bar(-4,-1,8,3,Color("c02621") if shell else Color("de8f37"))
		bar(-4,-1,8,1,Color("ff9973") if shell else Color("fff3ae"))
		bar(3,-2,2,5,GOLD)
		hud.draw_set_transform(Vector2.ZERO)

func draw_tool_spray(origin,scale_,amount):
	var travel=clampf(1.-marker/.16,0.,1.)
	# Pixelated droplets fan out from the tool at the point of contact.
	for i in amount:
		var phase=i*2.399+weapon.shots*.43
		var distance=(12.+(i%7)*4.)*(.44+travel)
		var offset=Vector2(cos(phase)*distance,sin(phase)*distance*.53-travel*14.)
		var pos_=(origin+offset*scale_).round()
		var tone=Color("df292a") if i%3==0 else Color("820d23")
		var radius=scale_*(2. if i%4==0 else 1.)
		bar(pos_.x,pos_.y,radius,radius*(1.9 if i%5==0 else 1.),tone)

func draw_head_shards(origin,scale_):
	var t=1.-head_break_fx/.32
	for i in 12:
		var phase=i*2.399
		var distance=(12.+i%5*7.)*(.25+t)
		var offset=Vector2(cos(phase)*distance,sin(phase)*distance*.58+t*t*22.)
		var at=(origin+offset*scale_).round()
		var tone=Color("c5b7a5") if i%3==0 else Color("3b333b")
		bar(at.x,at.y,maxf(2.,2.*scale_),maxf(2.,(1.+i%2)*scale_),tone)

func draw_brush_gauge(x,gw,y):
	var left=weapon.brush_left
	var color=RED if left<=2 else GOLD
	txt("%d/%d"%[left,Arms.BRUSH_LIFE],x+gw*.29,y+49,20,color)
	var side_=minf(24.,gw*.19)
	var icon=Rect2(x+gw*.58,y+30,side_,side_)
	hud.draw_texture_rect(HEAD_ITEM,icon,false)
	txt("×%d"%weapon.brush_spares,x+gw*.84,y+49,18,HEAD_GREEN if weapon.brush_spares>0 else IVORY)
	var width=gw-22.
	if weapon.stage_r==Arms.HEAD_SWAP:
		bar(x+11,y+55,width,4,Color("53383a"))
		bar(x+11,y+55,width*clampf(weapon.progress/Arms.TIMES[Arms.HEAD_SWAP],0.,1.),4,HEAD_GREEN)
	else:
		var step_=width/Arms.BRUSH_LIFE
		for i in Arms.BRUSH_LIFE:
			bar(x+11+i*step_,y+55,step_-1,4,color if i<left else Color("53383a"))

func draw_shaker_gauge(x,gw,y):
	var charge=weapon.shaker_battery
	var color=CYAN if charge>20. else RED
	txt("%d%%"%floori(charge),x+gw*.5,y+49,22,color)
	var step_=(gw-22.)/10.
	for i in 10:
		bar(x+11+i*step_,y+55,step_-1,4,Color("53383a"))
		var fraction=clampf((charge-i*10.)/10.,0.,1.)
		if fraction>0.:bar(x+11+i*step_,y+55,(step_-1)*fraction,4,color)

func centro_reticula_historia()->Vector2:
	var centro=hud.size*.5
	var partida=get("sim")
	if not partida or not partida.es_historia() or not Arms.firearm(gun) or not is_instance_valid(camera):return centro
	var dir:Vector2=partida.direccion_apuntado_historia(Vector2(yaw,pitch),gun)
	var eje=Vector3(sin(dir.x)*cos(dir.y),sin(dir.y),-cos(dir.x)*cos(dir.y))
	var coordenada=camera.unproject_position(camera.global_position+eje*10.)
	var pantalla=camera.get_viewport().get_visible_rect().size
	return coordenada*hud.size/pantalla if pantalla.x>0. and pantalla.y>0. else centro

func mostrar_reticula()->bool:
	var partida=get("sim")
	# Historia no muestra cruceta ni marcador de impacto: el jugador se guía por la vista 3D.
	if partida and partida.es_historia():return false
	return state=="play" and not map and not tour and hp>0 and not (pos.y<-.01 and has_node("Centro"))

func draw_reticle():
	if arcade_mode and has_method("remate_tercera_activo") and call("remate_tercera_activo"):return
	if not mostrar_reticula():return
	var center=(hud.size*.5).round()
	var spread=(3. if arcade_mode and weapon.get("arcade_ads",false) else 5.)+(flash*(62. if gun==Arms.SHOTGUN else 29.) if Arms.firearm(gun) else 0.)
	for i in 4:
		var axis=Vector2.RIGHT.rotated(i*PI*.5)
		hud.draw_line(center+axis*spread,center+axis*(spread+6.),INK,4)
		hud.draw_line(center+axis*spread,center+axis*(spread+6.),IVORY,2)
		if arcade_mode:
			var efecto=feedback_arcade.intensidad(clock)
			if efecto>0.:
				var largo:float=feedback_arcade.largo()
				var col:Color=feedback_arcade.color()
				col.a=minf(1.,efecto*1.9)
				var inner=6.+efecto*5.
				var diagonal=axis.rotated(PI*.25)
				hud.draw_line(center+diagonal*inner,center+diagonal*(inner+largo),Color(0,0,0,col.a*.85),4.)
				hud.draw_line(center+diagonal*inner,center+diagonal*(inner+largo),col,3. if feedback_arcade.last_efecto>0 else 2.)
		elif marker>0:hud.draw_line(center+axis.rotated(.785)*8,center+axis.rotated(.785)*16,RED,3)

func paint():
	var size_=hud.size
	var w=size_.x
	var h=size_.y
	var center=size_*.5
	var u=minf(w,h)
	var vertical=w<h
	var pad=69. if not vertical else 75.
	var y=h-pad
	var cx=w*.5
	var cy=h*.5
	if touch:
		if pad_input.layout(size_):jump=false
		if state=="pause":
			draw_settings(cx,cy)
			return
	# Heat, grit and ash over the game, beneath the interface.
	for j in 17:
		var width=ceilf(u*.010)
		var tint=Color(.017,.007,.037,(1.-j/17.)*.064)
		bar(0,width*j,w,width,tint)
		bar(0,h-width*(1+j),w,width,tint)
		bar(width*j,0,width,h,tint)
		bar(w-width*(1+j),0,width,h,tint)
	for j in 51:
		var e=Vector2(fposmod(j*731.+clock*19.+sin(clock*1.6+j)*13.-yaw*w*.36,w),fposmod(j*213.-clock*(23.+j%29)+pitch*h*.65,h))
		bar(e.x,e.y,1+j%2,1+j%3,Color(1.,.4+.22*sin(j),.13,.53+.3*sin(j+clock*3.1)))
	if state=="title":
		bar(0,0,w,h,Color(.018,.006,.02,.22))
		var tw=minf(w*.91,610.)
		var logo_h=tw*TITLE.get_height()/TITLE.get_width()
		var yy=h*.082 if not vertical else h*.178
		txt("A N D Ú J A R",cx,yy,21,GOLD)
		for sign_ in [-1,1]:
			bar(cx+sign_*127-38,yy-9,76,2,Color("bd5b38"))
			diamond(Vector2(cx+sign_*169,yy-8),4,GOLD)
		hud.draw_texture_rect(TITLE,Rect2(cx-tw*.5,yy+8,tw,logo_h),false)
		txt("CENTRO HISTÓRICO  ·  ANDÚJAR" if has_node("Centro") else "LA ROMERÍA DE LOS MUERTOS",cx,yy+logo_h+36,16,IVORY)
		var y0=h*(.691 if vertical else .733)
		bar(cx-131,y0-27,262,47,Color("190f18"))
		bar(cx-128,y0-24,256,41,Color("933223"))
		bar(cx-128,y0-24,256,2,Color("ff8e47"))
		bar(cx-128,y0+15,256,2,Color("56202a"))
		txt("EXPLORAR" if tour else "INICIAR PARTIDA",cx,y0+4,18,IVORY)
		if touch:
			txt("Izquierda para moverte  ·  Derecha para mirar",cx,y0+55,16)
			txt("Abre el mapa para orientarte" if tour else "Arrastra Fuego para apuntar y disparar",cx,y0+79,16,GOLD)
			txt("Ajusta la cámara en Pausa",cx,y0+103,16)
		else:
			txt("WASD   Mover     ·     Mayús   Correr     ·     Ratón   Mirar     ·     Espacio   Saltar" if tour else "WASD   Mover     ·     Mayús   Correr     ·     Ratón   Apuntar y disparar     ·     Espacio   Saltar",cx,y0+54,16)
			txt("I   Inventario     ·     M   Mapa     ·     R   Recargar     ·     Q   Arma     ·     N   Sonido     ·     P   Pausa" if get("inventory") else "R   Recargar     ·     1–4 / Q   Arma     ·     M   Mapa     ·     N   Sonido     ·     P   Pausa",cx,y0+79,15,GOLD)
		if not sin_npc and has_method("draw_arena"):
			txt(("" if touch else "H   ")+("ARENA" if has_node("Centro") else "CENTRO"),w-55,h-14,13,GOLD)
			txt("TRAVESÍA" if touch else "C   TRAVESÍA",56,h-14,13,GOLD)
		txt("© OpenStreetMap   ·   PNOA IGN",cx,h-14,12,Color("bfb4ab"))
		return
	if not tour:draw_gun(w,h,y)
	screen_damage.veil(hud,Vector2(w,y),hp,clock)
	draw_reticle()
	screen_damage.indicator(hud,center,u,yaw)
	if has_method("compass"):call("compass",cx,vertical)
	else:
		var dist=maxf(0.,(gates[stage] if stage<3 else end)-s)
		var delta=at(minf(end,s+7.),0)-pos
		var angle=angle_difference(yaw,atan2(delta.x,-delta.z))
		var bearing=Vector2.UP.rotated(angle)
		var guide=Vector2(cx,47)
		var place=route.street(s_game(s))
		txt(place,cx,24,16)
		hud.draw_circle(guide,15,Color(.03,.02,.06,.75))
		hud.draw_colored_polygon(PackedVector2Array([guide+bearing*12,guide-bearing*7+bearing.orthogonal()*6,guide-bearing*4,guide-bearing*7-bearing.orthogonal()*6]),GOLD)
		txt("%d m"%ceili(dist),cx+58,53,14,GOLD)
		for k in 3:
			var anchor=Vector2(cx-82+k*23,47)
			diamond(anchor,10,INK)
			diamond(anchor,8,Color(COLORS[k]) if stage>=k else Color("695658"))
			if stage<=k:diamond(anchor,5,INK)
		if msg_time>0:txt(notice,cx,88,14 if vertical else 16,GOLD)
		elif dist<27 and stage<3:txt("GUARDIANES DEL SELLO   ·   %d"%remaining(),cx,88,16,RED)
		elif stage==3:txt("EVACUACIÓN",cx,88,16,CYAN)
	# Riveted lower strip. Four gauges remain visible on narrow phones.
	if not tour:
		bar(0,y,w,pad,Color("17151c"))
		bar(0,y,w,3,Color("9c745a"))
		bar(0,y+3,w,2,Color("442f31"))
		bar(0,h-4,w,4,INK)
		var gw=w/4.
		for k in range(4):
			var x=k*gw
			var mid=x+gw*.5
			bar(x+1,y+6,gw-2,pad-11,Color("302931"))
			bar(x+4,y+9,gw-8,pad-17,Color("211d27"))
			for t in [-1,1]:hud.draw_circle(Vector2(mid+t*(gw*.5-9),y+12),2,Color("987360"))
			var tint=[RED,CYAN,GOLD,IVORY][k]
			var name_=Arms.NAMES[gun] if weapon.stage_r==0 else "RECARGANDO"
			if gun==Arms.BRUSH:
				if weapon.stage_r==Arms.HEAD_SWAP:name_="CAMBIANDO"
				elif weapon.brush_left==0:name_="CABEZAL ROTO"
				if k==2 and weapon.brush_left==0:tint=RED
			elif gun==Arms.SHAKER and k==2:tint=CYAN if weapon.shaker_battery>=Arms.SHAKER_COST else RED
			txt(["VIDA","ARMADURA",name_,"BAJAS"][k],mid,y+21,13,tint)
			if k==2 and gun==Arms.BRUSH:draw_brush_gauge(x,gw,y)
			elif k==2 and gun==Arms.SHAKER:draw_shaker_gauge(x,gw,y)
			else:
				var rounds="%d / ∞"%weapon.mag if gun==Arms.SIDEARM else "%d / %d"%[weapon.tube,maxi(0,shells-weapon.tube)]
				if gun==Arms.RIFLE:rounds="%d / %d"%[weapon.rifle,weapon.reserve]
				txt([str(hp),str(armour),rounds,str(killed)][k],mid,y+51,22 if k==2 else 27,IVORY)
				if k==2:
					var cap=Arms.TUBE if gun==Arms.SHOTGUN else (Arms.CLIP if gun==Arms.RIFLE else Arms.PISTOL)
					for slot in cap:
						var step_=(gw-22.)/cap
						bar(x+11+slot*step_,y+55,step_-1,4,GOLD if slot<Arms.loaded(weapon) else Color("53383a"))
			if k<2:bar(x+11,y+55,(gw-22)*clampf((hp if k==0 else armour)/100.,0.,1.),4,tint)
	if touch:draw_pad()
	if map and has_method("arena_map"):call("arena_map",w,y)
	elif map:
		bar(0,0,w,y,Color(.03,.02,.065,.9))
		var sc=minf(w*.85/route.extent.size.x,(y-98)/route.extent.size.y)
		var base=Vector2(cx,y*.5)-route.extent.get_center()*sc
		var pts=PackedVector2Array()
		for i in range(0,trail.size(),3):pts.append(base+route.center(s_game(i))*sc)
		hud.draw_polyline(pts,IVORY,4)
		for i in range(3):diamond(base+route.center(s_game(gates[i]))*sc,8,Color(COLORS[i]))
		for item in loot:
			if item.kind==Arms.HEAD_PICKUP:
				var point=base+route.center(s_game(item.s))*sc
				diamond(point,5,INK)
				diamond(point,4,HEAD_GREEN)
		var p=base+route.center(s_game(s))*sc
		hud.draw_circle(p,8,CYAN)
		hud.draw_line(p,p+Vector2.UP.rotated(yaw)*19,CYAN,4)
		txt("ANDÚJAR   ·   "+route.street(s_game(s)),cx,31,16)
		txt("◆ RECAMBIO",cx,y-31,13,HEAD_GREEN)
		txt("PLAZA DE ESPAÑA    ·    %d m"%int(end-s),cx,y-14,16,GOLD)
	if state!="play":
		bar(0,0,w,h,Color(.03,.01,.04,.82))
		txt({"won":"HAS SOBREVIVIDO","dead":"HAS CAÍDO","pause":"PAUSA"}[state],cx,cy-47,37,GOLD)
		txt((("%d bajas    ·    %d rescatados" if get("beacon") else "%d bajas    ·    %d campanas")%[killed,stage]) if has_method("draw_arena") else ("%d bajas    ·    %d m    ·    %d sellos"%[killed,s,stage]),cx,cy,19)
		var retry_text="REINTENTAR" if has_method("draw_arena") else "REINTENTAR DESDE EL CONTROL"
		if get("beacon"):
			var mission=get("sim").rescue
			retry_text="REINTENTAR  ·  "+mission.STAGES[mission.stage()]
		txt("JUGAR DE NUEVO" if state=="won" else ("CONTINUAR" if state=="pause" else retry_text),cx,cy+48,18,RED)

func review():
	state="title"
	await snap("portada")
	state="play"
	for row in [["colon",0,0.,0],["romeria",3.,0.,1],["fleming",382.,.17,0],["memphis",489.,-.18,1],["jamuga",878.,0.,1],["correos",1197.,0.,0],["espana",1253.,0.,1]]:
		s=row[1]
		pos=at(s,0)
		yaw=heading(s)+row[2]
		pitch=-.034
		gun=row[3]
		if s>50:
			foes.clear()
			for j in range(3):spawn(s+5+j*3,[-1.4,1.5,.1][j],j)
			stage=0 if s<gates[0] else (1 if s<gates[1] else 2)
			make_gate()
		update_view()
		await snap(row[0])
	get_tree().quit()

func snap(name_):
	for i in 4:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://revision/"+name_+".png"))
	print("Captura ",name_)
