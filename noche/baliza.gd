extends Node3D
const Mission=preload("res://noche/evacuacion.gd")
const Flight=preload("res://noche/ambiente/helicoptero.gd")
const RESCUE=preload("res://noche/rescate.png")
const RUN=preload("res://noche/huida.png")
# Bounds in the atlas end at the soles so all three silhouettes meet the pavement.
const POSES=[Rect2(48,72,499,538),Rect2(650,74,579,540),Rect2(70,697,491,540)]
const FLARE=Rect2(736,636,495,591)
var people=[]
var routes=[]
var escape_time=[0.,0.,0.,0.,0.]
var local_id=1
var caches=[]
var loot_sprites=[]
var car_sign=Node3D.new()
var siren=AudioStreamPlayer.new()
var alarm_started=false
var flares=[]
var pads=[]
var shot_time=[0.,0.,0.,0.]
var encounter=preload("res://noche/aljibe.gd").new()
var poison=MeshInstance3D.new()
var previous=-1
var zone=Node3D.new()
var chopper=Flight.new()
var rotor=AudioStreamPlayer3D.new()
var roof=Mission.Roof.new()
var scaffold_sign=Node3D.new()
var pad_sign=Node3D.new()
var flames=MeshInstance3D.new()
var smoke=MeshInstance3D.new()
const WRECK=Vector3(-45,1.3,103)

func sprite(region,height):
	var sp=Sprite3D.new()
	sp.texture=RESCUE
	sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sp.region_enabled=true
	sp.region_rect=region
	sp.pixel_size=height/region.size.y
	sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sp)
	return sp

func setup(level):
	level.has_roof=true
	add_child(roof)
	add_child(scaffold_sign)
	scaffold_sign.position=Mission.Roof.BASE
	sign_at(scaffold_sign,"ESCALERA",2.5)
	add_child(pad_sign)
	pad_sign.position=Mission.Roof.PAD
	sign_at(pad_sign,"HELIPUERTO",2.2)
	var m=Mission.new()
	m.setup(level)
	for i in preload("res://noche/partida.gd").DROP_LIMIT:
		var pair=[preload("res://noche/objetos/Botiquin.tscn").instantiate(),preload("res://noche/objetos/Cartuchos.tscn").instantiate()]
		for sprite_ in pair:
			add_child(sprite_)
			sprite_.visible=false
		loot_sprites.append(pair)
	add_child(siren)
	siren.stream=Mission.SIREN
	siren.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE if OS.has_feature("web") else AudioServer.PLAYBACK_TYPE_STREAM
	siren.volume_db=0.
	add_child(car_sign)
	car_sign.position=m.car.position
	sign_at(car_sign,"ESCOPETA",2.3)
	for i in m.caches.size():
		var box=preload("res://noche/objetos/Cartuchos.tscn").instantiate()
		box.position=m.caches[i]
		add_child(box)
		caches.append(box)
		sign_at(box,preload("res://noche/armas.gd").NAMES[Mission.GUNS[i]],1.05)
	for i in 4:
		var stick=sprite(FLARE,.82)
		stick.position=m.hidden[i]+Vector3.UP*.47
		sign_at(stick,"BENGALA",.65)
		flares.append(stick)
		var pad=signal_light(.82,.09)
		pad.position=Mission.ZONE+Mission.PADS[i]+Vector3.UP*.1
		sign_at(pad,"LANZAR",.95)
		pads.append(pad)
	add_child(encounter)
	sign_at(encounter.gallery.gun,"MÁUSER 1893",.42)
	encounter.gallery.gun.get_child(-1).pixel_size=.0022
	for i in 5:
		var sp=sprite(POSES[i%3],1.09)
		sp.position=m.civilians[i]+Vector3.UP*.545
		people.append(sp)
		# Use the centre navigation graph to avoid crossing walls during escape.
		var path=level.nodes.get_point_path(level.nodes.get_closest_point(m.civilians[i]),level.nodes.get_closest_point(Mission.ZONE))
		if path.size()>0 and level.visible(m.civilians[i],path[0]):path.insert(0,m.civilians[i])
		routes.append(path)
		sign_at(sp,Mission.REWARDS[i],1.02)
	add_child(zone)
	zone.position=Mission.ZONE
	sign_at(zone,"DEFENSA",3.)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("50ffd2")
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var ring=ImmediateMesh.new()
	ring.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	for i in 48:
		var a=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/48.)
		var b=Vector3.RIGHT.rotated(Vector3.UP,(i+.78)*TAU/48.)
		var r=Mission.RADIUS
		for point in [a*r,b*r,b*(r-.26),a*r,b*(r-.26),a*(r-.26)]:
			ring.surface_add_vertex(point+Vector3.UP*.065)
	ring.surface_end()
	var circle=MeshInstance3D.new()
	circle.mesh=ring
	zone.add_child(circle)
	poison.mesh=ring
	poison.scale=Vector3.ONE*2.7/Mission.RADIUS
	var red=mat.duplicate()
	red.albedo_color=Color("ff3214")
	poison.material_override=red
	add_child(poison)
	add_child(chopper)
	for plume in [flames,smoke]:
		var fire=plume==flames
		plume.mesh=QuadMesh.new()
		plume.mesh.size=Vector2(7,9) if fire else Vector2(10,18)
		var material=ShaderMaterial.new()
		material.shader=preload("res://noche/fuego.gdshader") if fire else preload("res://noche/ambiente/bruma.gdshader")
		plume.material_override=material
		plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plume)
	rotor.stream=preload("res://noche/ambiente/rotor.ogg")
	rotor.volume_db=-12
	rotor.unit_size=18.
	rotor.max_distance=68.
	chopper.add_child(rotor)

func sign_at(parent,title,height):
	var label=Label3D.new()
	label.text="◆ "+title
	label.modulate=Color("73ffe4")
	label.outline_size=12
	label.font_size=42
	label.pixel_size=.006
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y=height
	parent.add_child(label)

func update(sim,clock,running,dt=0.):
	var cam=get_viewport().get_camera_3d()
	for i in 5:
		var sp=people[i]
		var bit=1<<i
		var goal=sim.rescue.civilians[i]
		var saved=bool(sim.bells&bit)
		if saved and not (previous&bit):escape_time[i]=2.6
		if not saved:escape_time[i]=0.
		var path=routes[i]
		var frame=0
		if saved and escape_time[i]>0. and path.size()>1:
			if running:escape_time[i]=maxf(0.,escape_time[i]-dt)
			var travel=(2.6-escape_time[i])*5.
			frame=int(travel*2.2)%4
			for j in range(1,path.size()):
				var length_=path[j-1].distance_to(path[j])
				goal=path[j-1].move_toward(path[j],travel)
				sp.flip_h=(path[j]-path[j-1]).dot(cam.global_basis.x)<0.
				if travel<=length_:break
				travel-=length_
		if saved:
			sp.texture=RUN
			sp.region_rect=Rect2(frame*315,[0,319,637][i%3],315,314)
			sp.pixel_size=.0057
			sp.position=goal+Vector3.UP*.89
		else:
			if sp.texture!=RESCUE:
				sp.texture=RESCUE
				sp.region_rect=POSES[i%3]
				sp.pixel_size=1.09/sp.region_rect.size.y
			sp.flip_h=i>=3
			sp.position=goal+Vector3.UP*.545
		sp.visible=not saved or escape_time[i]>0.
		sp.modulate.a=clampf(escape_time[i]*2.,0.,1.) if saved else 1.
		sp.get_child(0).visible=not saved and cam.global_position.distance_to(sp.position)>4.
	previous=sim.bells
	zone.get_child(0).visible=cam.global_position.distance_to(Mission.ZONE)>7.
	var mission=sim.rescue
	for i in loot_sprites.size():
		for kind in 2:
			var box=loot_sprites[i][kind]
			box.visible=i<sim.drops.size() and sim.drops[i].kind==kind
			if box.visible:box.position=sim.drops[i].p+Vector3.UP*(.16+.06*sin(clock*4.+i))
	zone.visible=mission.found==15 and mission.held<Mission.HOLD and not mission.chapter
	roof.gate.visible=mission.held<Mission.HOLD
	scaffold_sign.position=Mission.Roof.PLATFORM if mission.chapter else Mission.Roof.BASE
	scaffold_sign.visible=mission.held>=Mission.HOLD and (mission.chapter and cam.position.y>Mission.Roof.HEIGHT or not mission.peak and cam.position.y<3.) and cam.position.distance_to(scaffold_sign.position)>4.
	pad_sign.visible=mission.guards_spawned and not mission.peak and not sim.enemies.any(func(e):return e.life>0)
	var owned=sim.players[local_id].owned if sim.players.has(local_id) else 1
	var distance=sim.players[local_id].p.distance_to(car_sign.position) if sim.players.has(local_id) else INF
	car_sign.visible=not (owned&Mission.SHOTGUN_BIT) and mission.held<Mission.HOLD and not mission.chapter and distance>4. and distance<20.
	# Resume from the mission clock only on transition. Repeated unpause
	# calls can restart the browser's sample on every frame.
	if mission.alarm<=0. or not running:
		if alarm_started:siren.stop()
		alarm_started=false
	elif not alarm_started:
		siren.play(maxf(0.,Mission.SIREN.get_length()-mission.alarm))
		alarm_started=true
	for i in caches.size():
		caches[i].visible=not (owned&(1<<Mission.GUNS[i]))
	for i in 4:
		flares[i].visible=sim.bells==31 and not (mission.found&(1<<i)) and cam.global_position.distance_to(flares[i].position)<12.
		if flares[i].visible:
			flares[i].position.y=.47+.045*sin(clock*3.+i)
			flares[i].get_child(0).visible=cam.global_position.distance_to(flares[i].position)>3.
		var fired=bool(mission.launched&(1<<i))
		shot_time[i]=minf(1.5,shot_time[i]+dt) if fired else 0.
		var pad=pads[i]
		pad.visible=zone.visible and shot_time[i]<1.5 and not mission.peak
		pad.get_child(0).visible=not fired
		pad.position.y=.1+shot_time[i]*22.
		pad.scale=Vector3(.17,39.,.17) if fired else Vector3.ONE
	encounter.animate(mission,clock,running)
	encounter.gallery.gun.visible=not (owned&Mission.RIFLE_BIT)
	poison.visible=mission.boss.life>0. and mission.warning>0.
	poison.position=mission.venom+Vector3.UP*.06
	flight(mission,clock,running)

func flight(mission,clock,running):
	var t=Mission.INTRO-mission.entrance
	chopper.visible=mission.peak>0 and not mission.resumed
	var airborne=chopper.visible and t<Mission.CRASH
	flames.visible=chopper.visible and not airborne
	smoke.visible=chopper.visible and t>2.65
	if chopper.visible:
		var contact=Mission.PIT+Vector3(-1,15.9,-1)
		var fall=clampf((t-2.65)/(Mission.CRASH-2.65),0.,1.)
		chopper.position=Vector3(-59,25,100).lerp(contact,minf(t/2.65,1.))
		if fall>0.:
			chopper.position=contact.lerp(WRECK,fall)
			chopper.position.y=lerpf(contact.y,WRECK.y,fall*fall)+sin(fall*PI)*1.5
		chopper.rotation=Vector3(fall*4.6,-.3+fall*5.2,-.08-fall*.19)
		chopper.spin(minf(t,Mission.CRASH))
		chopper.main.visible=airborne
		chopper.beacon.visible=airborne and chopper.beacon.visible
		smoke.position=chopper.position+Vector3.UP*7.
		flames.position=WRECK+Vector3.UP*3.
		flames.scale=Vector3.ONE*(1.+1.2*(1.-smoothstep(Mission.CRASH,Mission.CRASH+.8,t)))
	if airborne and running:
		rotor.pitch_scale=1.-.4*smoothstep(2.65,Mission.CRASH,t)
		if not rotor.playing:rotor.play()
	elif rotor.playing:rotor.stop()

func signal_light(radius,height):
	var light=MeshInstance3D.new()
	var shape=CylinderMesh.new()
	shape.top_radius=radius
	shape.bottom_radius=radius
	shape.height=height
	shape.radial_segments=12
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("ff432c")
	shape.material=mat
	light.mesh=shape
	add_child(light)
	return light
