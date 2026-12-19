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
var flares=[]
var pads=[]
var shot_time=[0.,0.,0.,0.]
var encounter=preload("res://noche/aljibe.gd").new()
var poison=MeshInstance3D.new()
var previous=-1
var zone=Node3D.new()
var chopper=Flight.new()
var rotor=AudioStreamPlayer3D.new()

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
	var m=Mission.new()
	m.setup(level)
	for i in 4:
		var box=preload("res://noche/objetos/Cartuchos.tscn").instantiate()
		box.position=m.caches[i]
		add_child(box)
		caches.append(box)
		sign_at(box,preload("res://noche/armas.gd").NAMES[Mission.GUNS[i]],1.05)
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
	sign_at(zone,"EVACUACIÓN",3.)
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
	zone.add_child(chopper)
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
	zone.visible=mission.found==15 and not mission.peak
	var owned=sim.players[local_id].owned if sim.players.has(local_id) else 1
	for i in 4:
		caches[i].visible=not (owned&(1<<Mission.GUNS[i]))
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
	var t=sim.rescue.held/Mission.HOLD
	chopper.position=Vector3(24.-14.*t,11.+17.*(1.-t)+sin(clock*2)*.24,11.)
	chopper.spin(clock)
	if zone.visible and running:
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
