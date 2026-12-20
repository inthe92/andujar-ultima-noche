extends SceneTree
# Bake the original Ayuntamiento artwork into independent, reusable Godot meshes.
# This never writes the layout or changes transforms in centro.tscn.
const DIR="res://noche/ayuntamiento/"
const HEIGHT=18.*(1.-81./384.)
const LEFT=-18.7
const LADDER=-13.65
const FRONT=-2.75
const RUNG_Z=-1.45
const HALF=19.7
const PAD=Vector3(-6.,HEIGHT,4.35)
const BLUE=Color("2a394b")
const STEEL=Color("b1c2cf")
const CLAMP=Color("cc3037")
const LIGHT=Color("ffedc5")
var mesh_builder=SurfaceTool.new()
static func rear(x):
	return 8.15-.16624*x

func panel(a,b,c,d,ink):
	mesh_builder.set_color(ink)
	for vertex in [a,b,c,a,c,d]:
		mesh_builder.set_uv(Vector2(vertex.x+vertex.y*.4,vertex.z+vertex.y)/3.)
		mesh_builder.add_vertex(vertex-pivot)

func beam(a,b,width,ink):
	var axis=a.direction_to(b)
	var u=axis.cross(Vector3.RIGHT if absf(axis.y)>.99 else Vector3.UP).normalized()*width*.5
	var v=axis.cross(u)
	var corners=[u+v,v-u,-u-v,u-v]
	for i in 4:
		var left=corners[i]
		var right=corners[(i+1)%4]
		panel(a+left,a+right,b+right,b+left,ink.darkened([.05,.26,.45,.16][i]))
	for p in [a,b]:panel(p+u+v,p+v-u,p-u-v,p+u-v,ink)


var pivot=Vector3.ZERO
func begin_part(origin):
	pivot=origin
	mesh_builder.clear()
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)

func save_part(label):
	var mesh=mesh_builder.commit()
	mesh.resource_name=label
	var err=ResourceSaver.save(mesh,DIR+label+".res",ResourceSaver.FLAG_COMPRESS)
	if err!=OK:
		push_error(error_string(err))
		quit(1)

func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	scaffold()
	deck()
	begin_part(Vector3(LADDER+.09,1.,RUNG_Z))
	for i in 10:
		var a=Vector3(LADDER+.09,1.,FRONT+.24+i*.21)
		beam(a,a+Vector3.BACK*.21,.19,CLAMP if i%2 else LIGHT)
	save_part("Barrera")
	quit()

# Six-sided galvanised tubes with a lit edge, darker underside and red couplers.
func tube(a,b,r=.052,ink=STEEL):
	var axis=a.direction_to(b)
	var u=axis.cross(Vector3.RIGHT if absf(axis.y)>.99 else Vector3.UP).normalized()*r
	for j in 6:
		var v=u.rotated(axis,TAU/6.)
		panel(a+u,a+v,b+v,b+u,ink.darkened([.35,.13,0.,.22,.55,.44][j]))
		u=v

func scaffold():
	var back=-.18
	var levels=5
	var rise=HEIGHT/levels
	for x in [LEFT,LADDER]:
		begin_part(Vector3(x,0,RUNG_Z))
		for z in [FRONT,back]:
			var foot=Vector3(x,0,z)
			tube(foot,foot+Vector3.UP*(HEIGHT+1.35),.075)
			beam(foot,foot+Vector3.UP*.23,.25,BLUE)
			for i in levels+1:
				var collar=foot+Vector3.UP*i*rise
				tube(collar-Vector3.UP*.085,collar+Vector3.UP*.085,.113,CLAMP)
			if z==FRONT:
				var brace=foot+Vector3(0,0,-.95)
				tube(foot+Vector3.UP*1.72,brace,.06)
				beam(brace,brace+Vector3.UP*.13,.22,BLUE)
		save_part("Pilares")
		begin_part(Vector3(x,0,RUNG_Z))
		for j in 45:
			var rung=Vector3(x,.26+j*HEIGHT/45.,FRONT)
			tube(rung,rung+Vector3.BACK*(back-FRONT),.047)
			if x==LADDER and j%5==0:
				tube(rung,rung+Vector3.BACK*.19,.067,CLAMP)
				tube(rung+Vector3.BACK*2.38,rung+Vector3.BACK*2.57,.067,CLAMP)
		save_part("Escalera" if x==LADDER else "Lateral")
	for i in range(1,levels+1):
		var y=i*rise
		begin_part(Vector3((LEFT+LADDER)*.5,y,RUNG_Z))
		var edge=Vector3(LEFT,y,FRONT)
		var right=Vector3(LADDER,y,FRONT)
		var depth=Vector3.BACK*(-FRONT if i==levels else back-FRONT)
		panel(edge,right,right+depth,edge+depth,Color("79838b"))
		for j in 6:
			var offset=depth*j/6.-Vector3.UP*.085
			beam(edge+offset,right+offset,.115,STEEL)
		panel(edge,edge+Vector3.UP*.26,right+Vector3.UP*.26,right,Color("c68c51"))
		for h in [.38,.72,1.08]:
			var offset=Vector3.UP*h
			tube(edge+offset,right+offset)
			for end in [edge,right]:
				tube(end+offset-Vector3.UP*.055,end+offset+Vector3.UP*.055,.09,CLAMP)
		for dx in [1.25,3.8]:
			var foot=edge+Vector3.RIGHT*dx
			tube(foot,foot+Vector3.UP*1.08,.04)
		tube(edge,right-Vector3.UP*rise,.038)
		tube(right,edge-Vector3.UP*rise,.038)
		if i<levels:
			tube(edge+depth,right+depth)
			tube(edge+depth+Vector3.UP,right+depth+Vector3.UP)

		save_part("Desembarco" if i==levels else "Plataforma")

func deck():
	begin_part(Vector3(0,HEIGHT,0))
	for i in 40:
		var x=lerpf(-HALF,HALF,i/40.)
		var end=lerpf(-HALF,HALF,(i+1)/40.)
		var a=Vector3(x,HEIGHT,0)
		var b=Vector3(end,HEIGHT,0)
		var c=b+Vector3.BACK*rear(end)
		var d=a+Vector3.BACK*rear(x)
		panel(a,b,c,d,Color("575e70") if i%2 else Color("535969"))
	save_part("Suelo")
	begin_part(Vector3(0,HEIGHT,8.15))
	for i in 40:
		var x=lerpf(-HALF,HALF,i/40.)
		var end=lerpf(-HALF,HALF,(i+1)/40.)
		var d=Vector3(x,HEIGHT,rear(x))
		var c=Vector3(end,HEIGHT,rear(end))
		beam(d+Vector3.UP*.32,c+Vector3.UP*.32,.64,Color("776058"))
		beam(d+Vector3.UP*.66,c+Vector3.UP*.66,.10,STEEL)
		if i%4==0:
			beam(d,d+Vector3.UP*.95,.14,BLUE)
			beam(d+Vector3.UP*.95,d+Vector3.UP*1.1,.19,Color("ff4934"))
	save_part("PretilTrasero")
	for x in [-HALF,HALF]:
		begin_part(Vector3(x,HEIGHT,0))
		var edge=Vector3(x,HEIGHT+.32,0)
		beam(edge,edge+Vector3.BACK*rear(x),.64,Color("776058"))
		save_part("PretilOeste" if x<0 else "PretilEste")
	begin_part(Vector3(0,HEIGHT,0))
	var pad=PAD+Vector3.UP*.025
	for i in range(-13,15,2):
		var mark=Vector3(i,HEIGHT+.012,.49)
		beam(mark,mark+Vector3.RIGHT,.025,LIGHT)
	save_part("Marcas")
	begin_part(PAD)
	for i in 64:
		var u=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/64.)
		var v=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/64.)
		panel(pad,pad+u*3.65,pad+v*3.65,pad,Color("205456"))
		panel(pad+u*3.65,pad+v*3.65,pad+v*3.92,pad+u*3.92,LIGHT)
		if i%4==0:
			var bulb=pad+u*4.12
			beam(bulb,bulb+Vector3.UP*.12,.18,Color("58ffd8"))
	for side in [-1,1]:
		var leg=pad+Vector3.RIGHT*1.12*side
		panel(leg+Vector3(-.31,.01,-2),leg+Vector3(.31,.01,-2),leg+Vector3(.31,.01,2),leg+Vector3(-.31,.01,2),LIGHT)
	panel(pad+Vector3(-1,.01,-.32),pad+Vector3(1,.01,-.32),pad+Vector3(1,.01,.32),pad+Vector3(-1,.01,.32),LIGHT)
	save_part("Helipuerto")
