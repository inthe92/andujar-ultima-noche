extends Node3D
const Mission=preload("res://noche/evacuacion.gd")
const Flight=preload("res://noche/ambiente/helicoptero.gd")
var people=[]
var routes=[]
var escape_time=[0.,0.,0.]
var previous=-1
var zone=Node3D.new()
var chopper=Flight.new()
var rotor=AudioStreamPlayer3D.new()

func setup(level):
	for i in 3:
		var sp=Sprite3D.new()
		sp.texture=preload("res://noche/huida.png")
		sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sp.region_enabled=true
		sp.region_rect=Rect2(0,[0,319,637][i],315,314)
		sp.pixel_size=.0057
		sp.position=level.GOALS[i]+Vector3.UP*.89
		add_child(sp)
		people.append(sp)
		# Use the centre navigation graph to avoid crossing walls during escape.
		var path=level.nodes.get_point_path(level.nodes.get_closest_point(level.GOALS[i]),level.nodes.get_closest_point(Mission.ZONE))
		if path.size()>0 and level.visible(level.GOALS[i],path[0]):path.insert(0,level.GOALS[i])
		routes.append(path)
		sign_at(sp,Mission.REWARDS[i],1.45)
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
	for i in 3:
		var sp=people[i]
		var bit=1<<i
		var goal=sim.level.GOALS[i]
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
		sp.position=goal+Vector3.UP*.89
		sp.region_rect.position.x=frame*315
		sp.visible=not saved or escape_time[i]>0.
		sp.modulate.a=clampf(escape_time[i]*2.,0.,1.) if saved else 1.
		sp.get_child(0).visible=not saved and cam.global_position.distance_to(sp.position)>4.
	previous=sim.bells
	zone.get_child(0).visible=cam.global_position.distance_to(Mission.ZONE)>7.
	zone.visible=Mission.count(sim.bells)>=2
	var t=sim.rescue.held/Mission.HOLD
	chopper.position=Vector3(24.*(1.-t),6.+17.*(1.-t)+sin(clock*2)*.24,11.)
	chopper.spin(clock)
	if zone.visible and running:
		if not rotor.playing:rotor.play()
	elif rotor.playing:rotor.stop()
