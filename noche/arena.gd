extends "res://noche/noche.gd"
const Match=preload("res://noche/partida.gd")
var sim
var district
const Mission=preload("res://noche/evacuacion.gd")
var beacon
var in_reveal=false
var shelter_saved=false
var last_chapter=0
var siege
var crowd=preload("res://noche/fauna.gd").new()
var facing=0.
var crystals=[]
var crates=[]
var orbs=[]
var avatars={}
var inputs={}
var room
var room_ids=[]
var net=false
var client=false
var linked=false
var me=1
var next_gun=1
var arsenal=15
var reload_seq=0
var last_reload={}
var local_stats=[0,0,0,0]
var bell_mask=0
var sync_test=false
var sync_weapon=-1
var ticks_test=0
const Packet=preload("res://noche/paquete.gd")
var waiting=false
var snapshots=0
var server_receives=0
var was_pause=false

func draw_arena(town):
	sim.level.render(town)
	if district:preload("res://noche/objetos.gd").dress($Centro,town.heat)

func _ready():
	var opts=OS.get_cmdline_user_args()
	sync_test="--net-test" in opts
	if sync_test:
		if "--shaker-test" in opts:sync_weapon=Arms.SHAKER
		elif "--brush-test" in opts:sync_weapon=Arms.BRUSH
	var open_centre="--centro" in opts and not get_tree().has_meta("map_selected") and not has_node("Centro")
	if "--travesia" in opts or open_centre:
		set_process(false)
		set_physics_process(false)
		carnage.free()
		city.cam.free()
		city.free()
		hud.free()
		get_tree().change_scene_to_file.call_deferred("res://noche/centro.tscn" if open_centre else "res://noche/noche.tscn")
		return
	if has_node("Centro"):
		district=preload("res://noche/centro.gd").new($Centro)
		siege=preload("res://noche/ambiente/asedio.gd").new()
		add_child(siege)
		siege.setup(district)
		facing=district.origin_yaw
		tour="--visita" in opts and "--host" not in opts and not opts.any(func(arg):return arg.begins_with("--join="))
		if "--vuelo" in opts and not tour:
			beacon=preload("res://noche/baliza.gd").new()
			add_child(beacon)
			beacon.setup(district)
	sim=Match.new(district)
	if district:
		crystals=district.bells
		crates=district.supplies
	else:
		build_arena_items()
	for i in Clan.BOLT_CAP:
		var bolt=Clan.icon()
		add_child(bolt)
		orbs.append(bolt)
	super._ready()
	if district and OS.has_feature("web") and "--coop" in opts:room=JavaScriptBridge.get_interface("equipo")
	if "--host" in opts:network("")
	for arg in opts:
		if arg.begins_with("--join="):network(arg.trim_prefix("--join="))
	if (net and not client) or (district and "--solo" in opts and not net):begin()

func build_arena_items():
	for i in 4:
		var root=Node3D.new()
		add_child(root)
		var tint=COLORS[i] if i<3 else "7df8ee"
		var point=sim.level.GOALS[i] if i<3 else sim.level.EXIT
		root.position=point
		var base=part(root,Vector3(0,.1,0),Vector3(1.96,.21,1.96),"302235")
		base.rotation.y=PI*.25
		part(root,Vector3(0,.21,0),Vector3(1.79,.037,1.79),tint).rotation.y=PI*.25
		part(root,Vector3(0,.24,0),Vector3(1.52,.04,1.52),"362031").rotation.y=PI*.25
		var bell=Node3D.new()
		root.add_child(bell)
		bell.position.y=1.38
		for j in 7:
			var mesh=MeshInstance3D.new()
			var ring=CylinderMesh.new()
			ring.bottom_radius=[.64,.58,.49,.42,.39,.33,.23][j]
			ring.top_radius=[.64,.49,.42,.39,.33,.23,.06][j]
			ring.radial_segments=12
			ring.height=.137
			var mat=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color(tint).darkened([.04,.47,.21,.33,.10,.26,.12][j])
			ring.material=mat
			mesh.mesh=ring
			mesh.position.y=j*.136
			bell.add_child(mesh)
		part(bell,Vector3(0,-.17,0),Vector3(.19,.28,.19),tint)
		part(bell,Vector3(0,.98,0),Vector3(.14,.28,.14),tint)
		crystals.append(root)
	for item in sim.items:crates.append(cache_box(item.kind))

func prepare():
	if siege:siege.reset()
	if lines:lines.reset()
	carnage.reset()
	screen_damage.clear()
	hurt=0.
	cases.clear()
	previous_sound=[0,0.,0.]
	previous_head_left=Arms.BRUSH_LIFE
	previous_head_spares=0
	head_break_fx=0.
	previous_shaker_battery=Arms.SHAKER_BATTERY
	last_reload.clear()
	enemy_sounds.clear()
	sim=Match.new(district)
	if beacon:
		sim.rescue=Mission.new()
		sim.rescue.setup(district)
		arsenal=1
		in_reveal=false
	bell_mask=0
	last_chapter=0
	sim.spawn(1)
	if beacon and ("--refugio" in OS.get_cmdline_user_args() or shelter_saved or ("--continuar" in OS.get_cmdline_user_args() and FileAccess.file_exists("user://refugio.save"))):
		sim.rescue.resume_at_shelter(sim)
		bell_mask=31
	if district and not tour:crowd.reset(self,district)
	if tour:
		sim.tour=true
		if "--espana" in OS.get_cmdline_user_args():
			sim.players[1].p=Vector3(-31,0,72)
			facing=-2.98
		sim.enemies.clear()
	if district:
		sim.players[1].dir.x=facing
	elif "--plaza" in OS.get_cmdline_user_args() and not net:
		sim.players[1].p=Vector3(40,0,16.9)
	elif "--policia" in OS.get_cmdline_user_args() and not net:
		# Last round for a quick look at all poses, only in this solo preview.
		var first=sim.enemies[0]
		var officer=sim.enemies.filter(func(e):return e.k==Clan.POLICE).front()
		first.p=officer.p
		first.home=first.p
		officer.p=Vector3(39.02,0,64.45)
		officer.home=officer.p
		# Let the reload finish in view before the rest of the group fires.
		for e in sim.enemies:e.delay+=3.
		officer.delay=.45
		sim.players[1].safe=1.
		officer.rounds=1
	elif "--descarga" in OS.get_cmdline_user_args() and not net:
		# Optional close encounter. Swap a romero for an existing volunteer.
		var first=sim.enemies[0]
		var medic=sim.enemies.filter(func(e):return e.k==Clan.RESCUE).front()
		first.p=medic.p
		first.home=first.p
		medic.p=Vector3(40.85,0,62.65)
		medic.home=medic.p
		medic.delay=1.32
	sim.online=net
	inputs.clear()
	if net and not client:
		for id in (room_ids if room else multiplayer.get_peers()):sim.spawn(id)
	next_gun=sync_weapon if sync_weapon>=0 else (0 if beacon else Arms.SHOTGUN)
	yaw=PI if beacon and sim.rescue.chapter else facing
	pitch=0
	local_stats=[0,0,0,0]
	msg_time=0
	clear_input()
	reflect()
	update_view()

func start_over():
	if client:return
	var start_tick=sim.tick
	prepare()
	sim.tick=start_tick

func begin():
	if state=="title":yaw=PI if beacon and sim.rescue.chapter else facing
	super.begin()
	if beacon and sim.rescue.chapter:say("REFUGIO  ·  ZONA SEGURA",2.)
	elif beacon:say("ÚLTIMO VUELO  ·  RESCATA A CINCO CIVILES",3.4)
	elif not tour:say("ACTIVA TRES CAMPANAS  ·  ESCAPA POR EL PALACIO",3.4)
	if net:music.stream_paused=false

func network(host):
	var peer=ENetMultiplayerPeer.new()
	client=host!=""
	var code=peer.create_client(host,24589) if client else peer.create_server(24589,3)
	if code!=OK:
		push_error("No se pudo iniciar ENet "+str(code))
		if sync_test:get_tree().quit(4)
		return
	net=true
	sim.online=true
	multiplayer.multiplayer_peer=peer
	if client:
		waiting=true
		multiplayer.connected_to_server.connect(func():
			me=multiplayer.get_unique_id()
			linked=true
			print("CONECTADO ",me)
		)
		multiplayer.connection_failed.connect(disconnected)
		multiplayer.server_disconnected.connect(disconnected)
	else:
		multiplayer.peer_connected.connect(func(id):
			sim.spawn(id)
			linked=true
			print("ALTA ",id," ",sim.players[id].p)
		)
		multiplayer.peer_disconnected.connect(func(id):
			inputs.erase(id)
			sim.players.erase(id)
		)

func disconnected():
	linked=false
	if sync_test:
		get_tree().quit(5)
		return
	if "--net-test" in OS.get_cmdline_user_args():return
	net=false
	client=false
	me=1
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	prepare()
	state="title"

@rpc("any_peer","call_remote","unreliable_ordered",1)
func controls(axes:Vector2,dir:Vector2,fire_:bool,jump_:bool,fast_:bool,weapon_id:int,sequence:int):
	if client or not net or not axes.is_finite() or not dir.is_finite():return
	accept_input(multiplayer.get_remote_sender_id(),axes,dir,fire_,jump_,fast_,weapon_id,sequence)

func accept_input(id,axes,dir,fire_,jump_,fast_,weapon_id,sequence):
	if not id in sim.players:return
	server_receives+=1
	inputs[id]={"axes":axes.limit_length(1.),"dir":Vector2(wrapf(dir.x,-PI,PI),clampf(dir.y,-1.19,1.19)),"fire":fire_,"jump":jump_,"fast":fast_,"gun":clampi(weapon_id,0,Arms.COUNT-1),"reload":sequence!=last_reload.get(id,0) or inputs.get(id,{}).get("reload",false),"tick":sim.tick}
	last_reload[id]=sequence

@rpc("authority","call_remote","unreliable",2)
func snapshot(bytes:PackedByteArray):
	if not client or not linked:return
	if not Packet.apply(sim,bytes) or not sim.players.has(me):return
	if snapshots==0:print("Estado inicial ",bytes.size()," bytes")
	snapshots+=1
	if waiting:
		waiting=false
		if sync_test:begin()
	reflect()

func selected_weapon():
	return next_gun

func swap(direction=1):
	var choice=selected_weapon()
	for i in Arms.COUNT:
		choice=posmod(choice+direction,Arms.COUNT)
		if arsenal&(1<<choice) and Arms.available(choice,shells):
			select_weapon(choice)
			return

func request_weapon(desired):
	if not arsenal&(1<<desired):
		say("BUSCA EL ARMA EN LA CIUDAD")
		return
	next_gun=desired

func _input(event):
	if room and (not net or waiting):return
	super._input(event)

func web_step():
	var slot=int(room.slot())
	if slot<=0:return false
	if not net:
		net=true
		sim.online=true
		me=slot
		client=me!=1
		linked=true
		waiting=client
		begin()
	if client:
		var encoded=room.receive()
		if encoded!="":snapshot(Marshalls.base64_to_raw(encoded))
	else:
		var batch=JSON.parse_string(room.poll())
		var ids=[]
		for value in batch[0]:ids.append(int(value))
		for id in room_ids:
			if id not in ids:
				inputs.erase(id)
				last_reload.erase(id)
				sim.players.erase(id)
		for id in ids:
			if not sim.players.has(id):sim.spawn(id)
		room_ids=ids
		for row in batch[1]:
			var v=row[1]
			var axes=Vector2(v[0],v[1])
			var aim=Vector2(v[2],v[3])
			if axes.is_finite() and aim.is_finite():
				accept_input(int(row[0]),axes,aim,bool(v[4]),bool(v[5]),bool(v[6]),int(v[7]),int(v[8]))
	return true

func _physics_process(dt):
	if room and not web_step():return
	if screenshots or (client and waiting):return
	if sync_test:
		ticks_test+=1
		if ticks_test>1200:
			print("TIEMPO AGOTADO")
			get_tree().quit(6)
	if state!="play" and not net:return
	pitch=clampf(pitch+dt*1.77*(float(Input.is_key_pressed(KEY_PAGEUP))-float(Input.is_key_pressed(KEY_PAGEDOWN))),-1.19,1.19)
	var axes=pad_input.stick+Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	yaw+=dt*2.7*(float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT)))
	if state!="play":axes=Vector2.ZERO
	var control={"axes":axes.limit_length(1.),"dir":Vector2(yaw,pitch),"fire":not tour and state=="play" and (firing or pad_input.firing_now() or Input.is_key_pressed(KEY_CTRL)),"jump":jump,"fast":Input.is_key_pressed(KEY_SHIFT),"gun":next_gun,"reload":reload_pressed}
	if reload_pressed:reload_seq+=1
	reload_pressed=false
	if sync_test:
		control.fire=true
		control.axes=Vector2(.33,-.28)
	jump=false
	if client:
		if room:
			room.input(JSON.stringify([axes.x,axes.y,yaw,pitch,int(control.fire),int(control.jump),int(control.fast),next_gun,reload_seq]))
		elif linked and multiplayer.multiplayer_peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:controls.rpc_id(1,control.axes,control.dir,control.fire,control.jump,control.fast,control.gun,reload_seq)
	else:
		inputs[1]=control
		for id in inputs.keys():
			if id!=1 and sim.tick-inputs[id].tick>14:inputs.erase(id)
		sim.step(inputs,dt)
		for entry in inputs.values():entry.reload=false
		if net and (sim.tick%3==0 or sim.finished):
			if room:
				room.push(Marshalls.raw_to_base64(Packet.write(sim)))
			elif not multiplayer.get_peers().is_empty():snapshot.rpc(Packet.write(sim))
		reflect()
	if sync_test and sim.players.size()>= (4 if "--four" in OS.get_cmdline_user_args() else 2):
		var id=sim.players.keys().filter(func(k):return k!=1)[0]
		if sim.players.values().all(func(p):return p.shots>0 and (sync_weapon<0 or p.gun==sync_weapon)) and (snapshots>=25 or server_receives>=87*(sim.players.size()-1)):
			print("RED OK · jugadores ",sim.players.size()," · disparos ",sim.players[id].shots," · estados ",snapshots," · órdenes ",server_receives)
			sync_test=false
			get_tree().create_timer(1.2 if client else .4).timeout.connect(clean_end)

func clean_end():
	set_physics_process(false)
	linked=false
	for sound in fx:sound.stop()
	music.stop()
	brush_motor.stop()
	shaker_motor.stop()
	if siege:siege.reset()
	if net:multiplayer.multiplayer_peer.close()
	await get_tree().create_timer(.26).timeout
	get_tree().quit()

func reflect():
	if not me in sim.players:return
	var p=sim.players[me]
	pos=p.p
	speed=p.v
	killed=p.kills
	var lost_health=maxi(0,hp-p.hp)
	var lost_armour=maxi(0,armour-p.armour)
	if hp<=0 and p.hp>0:screen_damage.clear()
	if state=="play" and p.hurt>.035 and (lost_health+lost_armour>0 or p.hurt>hurt+.07):
		# A snapshot may arrive after the peak or with a simultaneous pickup.
		if lost_health+lost_armour==0:lost_health=5
		damage_feedback(lost_health,lost_armour,p.angle,p.shocked)
	armour=p.armour
	hp=p.hp
	gun=p.gun
	shells=p.ammo
	if shells<=0 and gun==Arms.SIDEARM and next_gun==Arms.SHOTGUN:next_gun=Arms.SIDEARM
	flash=p.shot
	marker=p.hit
	cooldown=p.cool
	weapon=p
	var spare_gained=mechanism()
	hurt=p.hurt
	elapsed=sim.timer
	if int(steps/PI)!=int(p.step/PI) and pos.y<.3:audio("paso",-17.)
	steps=p.step
	if local_stats[0]<p.shots and Arms.firearm(gun):audio("bomba" if gun in [Arms.SHOTGUN,Arms.RIFLE] else "pistola",-3.,1.22 if gun==Arms.RIFLE else 1.)
	if local_stats[1]<p.collect:
		audio("recoge",-5.,.85)
		say("CABEZAL DE REPUESTO +1" if spare_gained else p.msg)
	if beacon and arsenal!=p.owned:
		var gained=p.owned & ~arsenal
		arsenal=p.owned
		for i in Arms.COUNT:
			if gained&(1<<i):
				next_gun=i
				say(Arms.NAMES[i]+" CONSEGUIDA")
	if local_stats[2]<p.leaps:audio("salto")
	if local_stats[3]<p.kills:
		audio("grito",-15.,.72)
		if lines and state=="play" and not tour and not muted and not map:lines.combat()
	local_stats=[p.shots,p.collect,p.leaps,p.kills]
	if beacon and bell_mask!=sim.bells:
		var gained=sim.bells & ~bell_mask
		for i in 5:
			if gained&(1<<i):
				say("RESCATE  ·  +"+Mission.REWARDS[i]+" PARA EL EQUIPO",2.)
				audio("recoge",-6.,1.2)
	elif not beacon and lines and sim.bells==7 and bell_mask!=7 and state=="play" and not tour and not muted and not map:lines.objective()
	if beacon and sim.rescue.chapter:
		if last_chapter!=sim.rescue.chapter:
			last_chapter=sim.rescue.chapter
			say(["","SERPIENTE ABATIDA · BAJA AL REFUGIO","CAPÍTULO II · LA ÚLTIMA SEÑAL","BATERÍA RECUPERADA · VUELVE"][last_chapter],3.)
		if pos.y< -3. and not shelter_saved:
			shelter_saved=true
			if OS.has_feature("web"):
				JavaScriptBridge.eval("try{localStorage.setItem('andujar.refugio','1');true}catch(e){false}")
			else:
				var save=FileAccess.open("user://refugio.save",FileAccess.WRITE)
				if save:save.store_line("1")
			say("REFUGIO · ZONA SEGURA",2.)
	bell_mask=sim.bells
	stage=Mission.count(bell_mask)
	foes=sim.enemies
	for i in crystals.size():
		crystals[i].visible=not beacon and not tour and ((not bool(bell_mask&(1<<i))) if i<3 else stage==3)
	for i in crates.size():
		crates[i].visible=not tour and sim.items[i].wait<=0
		if not district:crates[i].position=sim.items[i].p+Vector3.UP*.38
	for j in orbs.size():
		orbs[j].visible=j<sim.bolts.size()
		if orbs[j].visible:Clan.animate(orbs[j],sim.bolts[j],camera,clock)
	if net:
		for id in avatars:avatars[id].visible=false
		for id in sim.players:
			if id==me:continue
			if not avatars.has(id):
				var actor=Node3D.new()
				add_child(actor)
				var slot=id-1 if room or id==1 else sim.players.keys().find(id)
				actor.add_child(preload("res://noche/equipo.gd").new(slot))
				avatar_brush(actor)
				avatar_shaker(actor)
				if room:
					var tag=Label3D.new()
					tag.name="Alias"
					tag.position.y=2.15
					tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
					tag.font_size=40
					tag.pixel_size=.005
					tag.outline_size=10
					tag.modulate=CYAN
					tag.visibility_range_end=28.
					actor.add_child(tag)
				avatars[id]=actor
			if room:avatars[id].get_node("Alias").text=room.nameFor(id)
			avatars[id].visible=sim.players[id].hp>0 and pos.distance_squared_to(sim.players[id].p)>1.21
			avatars[id].position=sim.players[id].p
			avatars[id].rotation.y=-sim.players[id].dir.x
			var other=sim.players[id]
			var cutting_tool=other.gun==Arms.BRUSH
			avatars[id].get_node("Superviviente").pose(other,pos,yaw,not Arms.firearm(other.gun))
			var brush=avatars[id].get_node("Desbrozadora")
			brush.visible=cutting_tool
			if cutting_tool:
				var hilo=brush.get_node("Hilo")
				hilo.visible=other.brush_left>0
				brush.get_node("Cabezal").visible=hilo.visible
				hilo.mesh.material.albedo_color=Color("c61e2a") if other.brush_blood else Color("ccc0aa")
			var shaker=avatars[id].get_node("Vareador")
			shaker.visible=other.gun==Arms.SHAKER
			if shaker.visible:animate_avatar_shaker(shaker,other)
	if state=="won" and client and not sim.finished:begin()
	if state=="play":
		if hp<=0 and not net:stop("dead")
		if sim.finished:stop("won")

func avatar_brush(actor):
	var tool=Node3D.new()
	tool.name="Desbrozadora"
	actor.add_child(tool)
	part(tool,Vector3(.08,.99,-.67),Vector3(.068,.068,1.50),"909198")
	part(tool,Vector3(.08,1.05,-.38),Vector3(.78,.075,.09),"8d8e96")
	for x in [-.29,.45]:
		part(tool,Vector3(x,1.14,-.38),Vector3(.085,.20,.09),"25212a")
	part(tool,Vector3(.24,.89,.14),Vector3(.39,.30,.31),"2a2730")
	part(tool,Vector3(.08,.98,-1.37),Vector3(.46,.13,.32),"2b2630")
	part(tool,Vector3(.08,.90,-1.46),Vector3(.24,.10,.23),"302e34").name="Cabezal"
	part(tool,Vector3(.08,.91,-1.46),Vector3(.56,.035,.040),"ccc0aa").name="Hilo"
	tool.visible=false

func avatar_shaker(actor):
	var tool=Node3D.new()
	tool.name="Vareador"
	actor.add_child(tool)
	tool.position=Vector3(.16,1.12,-.20)
	part(tool,Vector3(0,0,-.77),Vector3(.060,.060,1.82),"36353e")
	part(tool,Vector3(0,-.04,.04),Vector3(.14,.16,.28),"26252e")
	part(tool,Vector3(0,.038,-.32),Vector3(.064,.021,.22),"4fa8d1")
	part(tool,Vector3(0,0,-1.68),Vector3(.24,.17,.26),"282833")
	for i in 2:
		var side_=-1. if i==0 else 1.
		var comb=Node3D.new()
		comb.name="Peine"+str(i)
		comb.position=Vector3(.10*side_,0,-1.8)
		tool.add_child(comb)
		part(comb,Vector3(.13*side_,0,0),Vector3(.30,.065,.08),"303039")
		for rod_index in 4:
			var rod=part(comb,Vector3((.045+rod_index*.075)*side_,.01,-.32),Vector3(.027,.027,.69),"77747b")
			rod.name="Varilla"+str(rod_index)
			rod.rotation.y=side_*(.025+.035*rod_index)
	tool.visible=false

func animate_avatar_shaker(tool,p):
	var swing=.22*sin(clock*48.) if Arms.shaking(p) else 0.
	var tint=Color("9b2634") if p.shaker_blood else Color("77747b")
	for i in 2:
		var comb=tool.get_node("Peine"+str(i))
		comb.rotation.y=swing*(-1. if i==0 else 1.)
		for rod in 4:
			comb.get_node("Varilla"+str(rod)).mesh.material.albedo_color=tint

func _process(dt):
	fit_window()
	if screenshots:return
	clock+=dt
	if beacon:beacon.local_id=me
	if beacon:beacon.update(sim,clock,state=="play" and not map,minf(dt,.1))
	if siege:siege.advance(minf(dt,.1),camera.global_position,yaw,pos.y>=0. and state=="play" and not map)
	if lines:lines.advance(dt,state=="play" and not tour and not muted and not map and hp>0)
	screen_damage.advance(dt)
	msg_time=maxf(0,msg_time-dt)
	if state=="title":
		yaw=facing+.08*sin(clock*.45)
		pitch=.01
	if not district:
		for box in crates:box.rotation.y=clock*1.72
		for root in crystals:
			root.get_child(3).position.y=1.34+.1*sin(clock*3)
			root.get_child(3).rotation.z=sin(clock*2)*.14
	for j in mini(orbs.size(),sim.bolts.size()):Clan.animate(orbs[j],sim.bolts[j],camera,clock)
	if state=="play":
		if district and not tour:crowd.advance(sim,camera,minf(dt,.075))
		time_since_cry+=dt
		if time_since_cry>4.:
			for e in foes:
				if e.awake and e.p.distance_to(pos)<10:
					audio("grito",-12.,Clan.VOICE[e.k])
					time_since_cry=0
					break
	update_tool_motors(dt)
	update_view()

func objective():
	if beacon:
		var m=sim.rescue
		if m.chapter==2:return Mission.STAIRS if pos.y<0. else m.civilians[1]
		if m.chapter:return Mission.RADIO if pos.y<0. or pos.distance_to(Mission.STAIRS)<1. else Mission.STAIRS
		if m.peak:return m.boss.p
		if m.launched==15:return Mission.ZONE
		var goal=Mission.ZONE
		var distance=INF
		for i in (5 if stage<5 else 4):
			var mask=bell_mask if stage<5 else (m.found if m.found<15 else m.launched)
			if mask&(1<<i):continue
			var target=m.civilians[i] if stage<5 else (m.hidden[i] if m.found<15 else Mission.ZONE+Mission.PADS[i])
			if target.distance_to(pos)<distance:
				goal=target
				distance=target.distance_to(pos)
		return goal
	var best=INF
	var q=sim.level.EXIT
	for i in 3:
		var bell=sim.level.GOALS[i]
		if not bell_mask&(1<<i) and pos.distance_to(bell)<best:
			best=pos.distance_to(bell)
			q=bell
	return q

func update_view():
	super.update_view()
	if not beacon or not sim.rescue or state!="play":return
	if sim.rescue.entrance<=0.:
		in_reveal=false
		return
	if not in_reveal:
		in_reveal=true
		var aim=Mission.PIT-pos
		yaw=atan2(aim.x,-aim.z)
		pitch=.09
	for pair in sprites:
		for node in pair:node.visible=false
	for id in avatars:avatars[id].visible=false
	var t=Mission.INTRO-sim.rescue.entrance
	var lift=smoothstep(.55,2.4,t)
	var shake=sin(t*76.)*.052*maxf(0.,1.-absf(t-1.)*.84)
	camera.position=Mission.PIT+Vector3(.32*sin(t),1.85+shake,-10.6+lift*2.35)
	camera.fov=83. if hud.size.y>hud.size.x else 56.
	camera.look_at(Mission.PIT+Vector3(0,.35+lift*2.31,0),Vector3.UP)

func paint():
	if beacon and sim.rescue and sim.rescue.entrance>0. and state=="play":
		var t=Mission.INTRO-sim.rescue.entrance
		var w=hud.size.x
		var h=hud.size.y
		var band=clampf(h*.105,28.,68.)
		bar(0,0,w,band,INK)
		bar(0,h-band,w,band,INK)
		txt("PLAZA DE ESPAÑA",w*.5,band*.5+5,14,GOLD)
		if t<1.6:
			txt("ALGO SE MUEVE BAJO LA PLAZA",w*.5,h-band*.5+6,15,IVORY)
		else:
			var size_=clampi(int(w/15.),14,34)
			txt("◆   B O S S   ◆",w*.5,h-band-9,16,GOLD)
			txt("LA SERPIENTE DEL ALJIBE",w*.5,h-band*.5+size_*.34,size_,Color("ffad70"))
			bar(w*.5-minf(w*.38,250.),h-band,minf(w*.76,500.)*smoothstep(1.6,2.55,t),3,RED)
		return
	super.paint()

func boss_meter(cx,vertical):
	var m=sim.rescue
	var fraction=clampf(m.boss.life/m.peak,0.,1.)
	var width=minf(440.,maxf(168.,hud.size.x-232.))
	var left=cx-width*.5
	var top=41. if vertical else 9.
	bar(left-6,top-5,width+12,45,Color("160e19e6"))
	txt("BOSS  ·  LA SERPIENTE DEL ALJIBE",cx,top+14,clampi(int(width/20),10,16),Color("ffdb9b"))
	bar(left,top+21,width,13,Color("cd8852"))
	bar(left+1,top+22,width-2,11,Color("3a1421"))
	bar(left+1,top+22,(width-2)*fraction,11,Color("cf2638"))
	bar(left+1,top+22,(width-2)*fraction,3,Color("ff7743"))
	for i in range(1,10):bar(left+width*i*.1,top+22,1,11,Color("390c1a"))
	txt("%d / %d"%[ceili(m.boss.life),m.peak],cx,top+32,12)
	var direction=m.boss.p-pos
	var angle=angle_difference(yaw,atan2(direction.x,-direction.z))
	var hint="◀" if angle<0 else "▶"
	if absf(angle)>.64:txt(hint,cx+signf(angle)*(width*.5+14.),top+30,17,GOLD)
	if hp<=0:txt("REAPARECIENDO",cx,top+59,15,IVORY)
	elif m.warning>0. and pos.distance_to(m.venom)<2.7:txt("¡VENENO!  ·  ESQUIVA",cx,top+59,15,Color("caff45"))

func compass(cx,vertical):
	if beacon and sim.rescue.peak and not sim.rescue.chapter:
		boss_meter(cx,vertical)
		return
	var delta=objective()-pos
	var angle=angle_difference(yaw,atan2(delta.x,-delta.z))
	var bearing=Vector2.UP.rotated(angle)
	var guide=Vector2(cx,47)
	txt("REFUGIO · ZONA SEGURA" if pos.y<0. else sim.level.district(pos),cx,24,16)
	if tour:
		txt("VISITA LIBRE",cx,48,13,GOLD)
		return
	hud.draw_circle(guide,15,Color(.03,.02,.06,.75))
	hud.draw_colored_polygon(PackedVector2Array([guide+bearing*12,guide-bearing*7+bearing.orthogonal()*6,guide-bearing*7-bearing.orthogonal()*6]),GOLD)
	txt("%d m"%ceili(delta.length()),cx+53,53,14,GOLD)
	for k in (0 if beacon else 3):
		var anchor=Vector2(cx-82+k*23,47)
		diamond(anchor,10,INK)
		diamond(anchor,8,Color(COLORS[k]))
		if not bell_mask&(1<<k):diamond(anchor,5,INK)
	if hp<=0 and net:txt("REAPARECIENDO",cx,88,18,RED)
	elif beacon:
		var mission=sim.rescue
		var text="RESCATA CIVILES  ·  %d/5"%stage
		var progress=0.
		if stage==5:
			text="BUSCA BENGALAS  ·  %d/4"%Mission.count(mission.found)
			if mission.found==15:text="PISA LOS LANZADORES  ·  %d/4"%Mission.count(mission.launched)
			if mission.launched==15:
				progress=mission.held/Mission.HOLD
				var left=ceili(Mission.HOLD-mission.held)
				text=("DEFIENDE LA PLAZA" if mission.defending else "VUELVE AL CÍRCULO")+"  ·  %d:%02d"%[left/60,left%60]
		if mission.chapter:
			progress=0.
			text="BAJA AL REFUGIO"
			if pos.y<0.:text="ACTIVA LA RADIO" if mission.chapter==1 else "VUELVE A LA RADIO"
			if mission.chapter==2:text="RECUPERA LA BATERÍA · CALDEREROS" if pos.y>=0. else "SUBE A LA PLAZA"
		if msg_time>0 and (mission.wave==0 or mission.chapter):text=notice
		for i in 5:
			if not (bell_mask&(1<<i)) and pos.distance_to(mission.civilians[i])<2.7:
				text="CUBRE AL CIVIL  ·  "+Mission.REWARDS[i]
				progress=mission.aid[i]/Mission.AID
		txt(text,cx,79,13 if vertical else 15,CYAN)
		if progress>0.:
			bar(cx-84,85,168,6,INK)
			bar(cx-83,86,166*progress,4,CYAN)
	elif msg_time>0:txt(notice,cx,88,14 if vertical else 16,GOLD)
	elif stage==3:txt("ENTRA EN EL PALACIO",cx,88,16,CYAN)
	elif objective().y>pos.y+2:txt("CAMPANA ALTA   ·   SUBE POR LAS RAMPAS",cx,86,14,GOLD)
	if net:txt("COOP   %d/4"%sim.players.size(),72,86 if touch else 25,15,CYAN)

func arena_map(w,y):
	var sc=minf(w/88.,(y-68)/76.)
	var base=Vector2(w/2-40*sc,y/2-38*sc)
	bar(0,0,w,y,Color(.03,.02,.065,.94))
	if district:
		sc=minf((w-50)/district.BOUNDS.size.x,(y-70)/district.BOUNDS.size.y)
		base=Vector2(w,y)*.5-district.BOUNDS.get_center()*sc
		var transform=Transform2D(0.,base).scaled_local(Vector2.ONE*sc)
		for j in district.rings.size():
			var outline=transform*district.rings[j]
			hud.draw_colored_polygon(outline,Color("946c55") if j==0 else Color("1d1924"))
			outline.append(outline[0])
			hud.draw_polyline(outline,Color("f1c798"),1.4)
		for cut in district.cuts:hud.draw_line(transform*cut[0],transform*cut[1],RED,4.)
		for tree in district.trees:hud.draw_circle(transform*district.xy(tree[0]),sc*1.35,Color("678957"))
		for entry in [[544,621,"Ollerías"],[600,566,"Caldereros"],[477,553,"Constitución"],[578,524,"Hoyo"],[576,488,"Valenciana"],[570,442,"Truco"],[460,510,"Correos"],[469,421,"Pza. de España"],[507,449,"San Miguel"]]:
			var anchor=transform*district.pt(entry[0],entry[1])
			txt(entry[2],anchor.x,anchor.y,12 if sc<2.3 else 14)
	else:
		hud.draw_rect(Rect2(base,Vector2(80,76)*sc),Color("483638"))
		for b in sim.level.BOXES:hud.draw_rect(Rect2(base+Vector2(b[0],b[1])*sc,Vector2(b[2],b[3])*sc),Color("171422"))
		for r in sim.level.RAMPS+[sim.level.BRIDGE]:
			hud.draw_rect(Rect2(base+r.position*sc,r.size*sc),Color("ac7857"))
	for item in sim.items:
		if not tour and item.wait<=0:
			var point=base+Vector2(item.p.x,item.p.z)*sc
			if item.kind==Arms.HEAD_PICKUP:
				diamond(point,5,INK)
				diamond(point,4,HEAD_GREEN)
			else:hud.draw_circle(point,2.8,[RED,GOLD,CYAN][item.kind])
	for i in 4:
		if crystals[i].visible:
			var p=crystals[i].global_position
			diamond(base+Vector2(p.x,p.z)*sc,8,Color(COLORS[i]) if i<3 else CYAN)
	if beacon:
		for i in 5:
			if bell_mask&(1<<i):continue
			var point=base+district.xy(sim.rescue.civilians[i])*sc
			diamond(point,9,Color(COLORS[i%3]))
			txt(Mission.REWARDS[i],point.x,point.y+22,13)
		var exit_pos=base+district.xy(objective() if sim.rescue.chapter else Mission.ZONE)*sc
		hud.draw_arc(exit_pos,Mission.RADIUS*sc,0,TAU,32,CYAN,2.)
		txt(("BATERÍA" if sim.rescue.chapter==2 and pos.y>=0 else "REFUGIO") if sim.rescue.chapter else "EVACUACIÓN",exit_pos.x,exit_pos.y-15,13,CYAN)
	for id in sim.players:
		var p=sim.players[id].p
		var pt=base+Vector2(p.x,p.z)*sc
		hud.draw_circle(pt,5,IVORY if id==me else CYAN)
		hud.draw_line(pt,pt+Vector2.UP.rotated(sim.players[id].dir.x)*17,IVORY,3)
	if beacon:txt("ÚLTIMO VUELO  ·  %d RESCATADOS"%stage,w*.5,23,16)
	else:txt("CENTRO DE ANDÚJAR" if tour else "LAS TRES CAMPANAS    ·    %d / 3"%stage,w*.5,23,16)
	if beacon and sim.rescue.chapter:txt("LA ÚLTIMA SEÑAL",w*.5,y-25,13,CYAN)
	elif beacon:txt("5 CIVILES · 4 BENGALAS · RESISTE 3 MIN",w*.5,y-25,13,CYAN)
	elif not tour:txt("◆ RECAMBIO",w*.5,y-25,13,HEAD_GREEN)
	txt("CORTES EN ROJO   ·   NORTE ARRIBA" if district else "RAMPAS EN COBRE   ·   CAMPANAS EN ROMBOS",w*.5,y-9,13,GOLD)

func review():
	if district:
		state="play"
		for row in [["constitucion",512,531,-2.49,.08],["correos",497,513,-2.56,.19],["paso",487,498,-2.90,.06],["espana",482,474,-2.98,.14],["miguel",471,454,1.63,.40],["ollerias",563,579,-.74,.17],["ermita",517,632,-1.03,.39],["hoyo",541,535,2.29,.17],["valenciana",562,510,-2.6,.09],["truco",541,469,-1.24,.15],["fuente",510,522,2.1,-.04],["banco",492,525,3.0,-.09],["jardines",513,476,-2.53,-.01],["farola",500,530,.73,.11],["plano",512,531,-2.49,0.]]:
			pos=district.place([row[1],row[2]])
			yaw=row[3]
			pitch=row[4]
			map=row[0]=="plano"
			print(row[0]," · libre ",not district.blocked(pos))
			update_view()
			await snap("centro_"+row[0])
		get_tree().quit()
		return
	state="title"
	await snap("portada")
	state="play"
	for row in [["mercao",40,67,0.,.03,0],["puente",39,51,0.,.17,1],["fleming",71,49,.55,.0,0],["parque",6,54,0.,0.,1],["correos",40,34,0.,.04,0],["palacio",40,16.9,0.,.12,0],["estandartes",40,11.4,0.,.08,0],["guardia",71,45,.53,.0,1],["mapa",40,66,0.,0.,1]]:
		pos=Vector3(row[1],0,row[2])
		yaw=row[3]
		pitch=row[4]
		gun=row[5]
		map=row[0]=="mapa"
		update_view()
		await snap(row[0])
	map=false
	pos=Vector3(40,0,57.7)
	pitch=0.
	yaw=0.
	gun=1
	update_view()
	await snap("caballo")
	var player=sim.players[1]
	player.p=pos
	sim.shoot(player,Vector3.FORWARD,Vector3.RIGHT)
	update_view()
	for i in 12:carnage.advance(.016,self)
	await snap("impacto")
	carnage.reset()
	pos=Vector3(40,0,13)
	pitch=0.
	gun=0
	update_view()
	for k in 2:
		var b=Clan.launch(1 if k==0 else 10,pos+Vector3((k-.5)*1.6,0,-3.3),Vector3.BACK*3.3)
		Clan.animate(orbs[k],b,camera,0.)
	await snap("ofrendas")
	get_tree().quit()
