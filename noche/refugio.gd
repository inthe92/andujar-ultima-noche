extends Node3D
# All dimensions in metres relative to the centre of the breach. +Z leads down.
const HALF=1.65
const EDGE=2.8
const DEPTH=3.6
const END=19.
const BRICK=Color(.65,.32,.2,.3)
const STONE=Color(.56,.51,.43,.7)
const IRON=Color(.12,.14,.15,.7)
const BULB=Color(1.,.7,.3,1.)
var gun=Node3D.new()
var surface=SurfaceTool.new()
var rats=[]
var remains=Sprite3D.new()

static func height(q):
	return -DEPTH*clampf((q.z+EDGE)/(2.*EDGE),0.,1.)

static func move(p,delta,origin,level):
	var q=p-origin
	var next=q+delta
	var inside=q.y<-.01 or (absf(q.x)<HALF-.25 and absf(q.z)<EDGE)
	if inside and next.z>=-EDGE:
		next.x=clampf(next.x,-HALF+.33,HALF-.33)
		next.z=minf(next.z,END-.38)
		next.y=height(next)
		return origin+next
	if inside:
		next.y=0.
		return origin+next
	var result=level.slide(p,delta)
	var r=result-origin
	if absf(r.x)<HALF+.12 and absf(r.z)<EDGE+.12:
		if q.z<=-EDGE and absf(r.x)<HALF-.25:
			result.y=height(r)
		elif absf(q.x)>=HALF+.12:result.x=p.x
		elif absf(q.z)>=EDGE+.12:result.z=p.z
	return result

func panel(a,b,c,d,color):
	var width=a.distance_to(b)
	var height_=a.distance_to(d)
	var points=[a,b,c,d]
	var uv=[Vector2.ZERO,Vector2(width,0),Vector2(width,height_),Vector2(0,height_)]
	for i in [0,1,2,0,2,3]:
		surface.set_uv(uv[i])
		surface.set_color(color)
		surface.add_vertex(points[i])

func box(center,size,color):
	for axis in 3:
		var x=Vector3.ZERO
		var y=Vector3.ZERO
		var z=Vector3.ZERO
		x[axis]=size[axis]*.5
		y[(axis+1)%3]=size[(axis+1)%3]*.5
		z[(axis+2)%3]=size[(axis+2)%3]*.5
		for side in [-1,1]:
			var p=center+z*side
			panel(p-x-y,p+x-y,p+x+y,p-x+y,color)

func arch(angle,z,r):
	return Vector3(r*cos(angle),1.68+r*.77*sin(angle)-DEPTH,z)

func _ready():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		var top=-i*DEPTH/20.
		var z=-EDGE+(i+.5)*EDGE/10.
		box(Vector3(0,top-.19,z),Vector3(HALF*2,.21,EDGE/10.),STONE)
		box(Vector3(0,top-.09,z-.125),Vector3(HALF*2,.044,.032),Color(.74,.67,.54,.7))
	box(Vector3(0,-DEPTH-.1,(END+EDGE)/2),Vector3(HALF*2,.2,END-EDGE),STONE)
	for sign_ in [-1,1]:
		var x=sign_*(HALF+.1)
		box(Vector3(x,-DEPTH*.5,0),Vector3(.2,DEPTH,EDGE*2),BRICK)
		box(Vector3(x,-DEPTH+.84,(END+EDGE)*.5),Vector3(.2,1.68,END-EDGE),BRICK)
		for y in [1.32,1.48]:
			box(Vector3(sign_*1.55,y-DEPTH,11.),Vector3(.07,.07,16.3),IRON)
		for z in [6.,12.,16.]:
			box(Vector3(sign_*1.4,.42-DEPTH,z),Vector3(.42,.12,2.4),Color(.38,.21,.12,.7))
			for offset in [-.94,.94]:
				box(Vector3(sign_*1.4,.2-DEPTH,z+offset),Vector3(.29,.4,.18),STONE)
	for i in 16:
		var a=i*PI/16.
		var b=(i+1)*PI/16.
		panel(arch(a,EDGE,HALF),arch(a,END,HALF),arch(b,END,HALF),arch(b,EDGE,HALF),BRICK)
		var left=arch(a,EDGE,HALF)
		var right=arch(b,EDGE,HALF)
		panel(left,right,Vector3(right.x,0,EDGE),Vector3(left.x,0,EDGE),STONE)
		for z in [EDGE,6.,9.,12.,15.,18.]:
			panel(arch(a,z,1.52),arch(a,z+.21,1.52),arch(b,z+.21,1.52),arch(b,z,1.52),STONE)
			panel(arch(a,z,1.52),arch(b,z,1.52),arch(b,z,HALF),arch(a,z,HALF),STONE)
			panel(arch(a,z+.21,1.52),arch(b,z+.21,1.52),arch(b,z+.21,HALF),arch(a,z+.21,HALF),STONE)
	for z in [3.2,9.2,15.2]:
		box(Vector3(0,-.89,z),Vector3(.12,.39,.12),IRON)
		box(Vector3(0,-1.03,z),Vector3(.49,.08,.42),IRON)
		box(Vector3(0,-1.15,z),Vector3(.26,.17,.23),BULB)
		for s in [-1,1]:box(Vector3(s*.088,-1.15,z-.122),Vector3(.019,.18,.015),IRON)
	box(Vector3(0,-2.,END+.1),Vector3(3.4,3.3,.2),BRICK)
	box(Vector3(0,-2.46,END-.04),Vector3(1.73,2.28,.07),IRON)
	for i in 10:box(Vector3(-.72+i*.16,-2.46,END-.09),Vector3(.06,2.22,.04),STONE)
	for z in [EDGE-.075,END-.16]:
		var label=Label3D.new()
		label.text="REFUGIO" if z<4 else "GALERÍA CERRADA"
		label.font_size=42
		label.pixel_size=.006
		label.modulate=Color("ffcc80")
		label.rotation.y=PI
		label.position=Vector3(0,-.34 if z<4 else -2.,z)
		add_child(label)
	# Field radio, wooden table and armory.
	box(Vector3(0,-2.76,17.74),Vector3(2.,.13,.77),STONE)
	for sign_ in [-1,1]:box(Vector3(sign_*.78,-3.18,17.74),Vector3(.1,.84,.59),IRON)
	box(Vector3(0,-2.4,17.7),Vector3(1.12,.62,.52),IRON)
	box(Vector3(.23,-2.31,17.426),Vector3(.45,.16,.03),BULB)
	for i in 6:box(Vector3(-.44+i*.061,-2.39,17.42),Vector3(.024,.43,.037),STONE)
	for i in 3:box(Vector3(.09+i*.16,-2.54,17.41),Vector3(.1,.09,.07),STONE)
	box(Vector3(-.42,-1.69,17.72),Vector3(.02,.93,.02),IRON)
	box(Vector3(-1.39,-2.85,9.),Vector3(.52,.14,2.),STONE)
	for z in [8.2,9.8]:box(Vector3(-1.39,-3.21,z),Vector3(.28,.76,.14),IRON)
	add_child(gun)
	gun.position=Vector3(-1.33,-2.58,9.)
	for row in [[0.,0.,1.12,.069,.076,"703e24"],[.4,-.052,.41,.13,.076,"8b512d"],[-.27,.05,.79,.035,.041,"4a5260"],[.04,.061,.28,.057,.058,"828596"],[.105,-.069,.12,.028,.034,"363536"],[-.61,.086,.038,.045,.02,"95867d"]]:
		var part=MeshInstance3D.new()
		part.mesh=BoxMesh.new()
		part.mesh.size=Vector3(row[4],row[3],row[2])
		part.position=Vector3(0,row[1],row[0])
		var iron=StandardMaterial3D.new()
		iron.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		iron.albedo_color=Color(row[5])
		part.material_override=iron
		gun.add_child(part)
	age_gallery()
	var geo=MeshInstance3D.new()
	geo.mesh=surface.commit()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://noche/refugio.gdshader")
	mat.set_shader_parameter("grit",preload("res://andujar/materiales/superficies.png"))
	geo.material_override=mat
	for rat in rats:rat.material_override=mat
	add_child(geo)
	surface=null

func thread(a,b,width,color):
	var cross_=(b-a).cross(Vector3.BACK).normalized()*width
	panel(a-cross_,a+cross_,b+cross_,b-cross_,color)

func web(side,z,span):
	var anchor=Vector3(1.48*side,-1.55,z)
	var rays=[]
	var silk=Color(.6,.56,.47,.04)
	for i in 9:
		var t=i/8.
		var end=anchor+Vector3(-side*t,1.66*t-.96-.26*sin(t*PI),sin(t*3.)*.25)*span
		rays.append(end)
		thread(anchor,end,.004,silk)
		if not i:continue
		for j in range(2,8):
			if (i*3+j)%13==0:continue
			var a=anchor.lerp(rays[i-1],j*.14)
			var b=anchor.lerp(end,j*.14)
			var mid=(a+b)*.5-Vector3.UP*.021
			thread(a,mid,.0028,silk)
			thread(mid,b,.0028,silk)

func age_gallery():
	var rng=RandomNumberGenerator.new()
	rng.seed=1936
	for row in [[-1,3.55,.93],[1,6.17,1.16],[-1,10.48,.96],[1,13.82,1.03],[-1,16.9,1.36]]:
		web(row[0],row[1],row[2])
	for i in 175:
		var x=rng.randf_range(.68,1.59)*(-1 if i%2 else 1)
		var k=rng.randf_range(.024,.135)
		var p=Vector3(x,-DEPTH+.012,rng.randf_range(3.,18.5))
		box(p,Vector3(k,.46*k,k*.63),STONE if i%3 else BRICK)
	for i in 6:
		var a=Vector3(1.14,-DEPTH+.042,10.2)+Vector3(rng.randf_range(-.24,.24),0,rng.randf_range(-.4,.4))
		var b=a+Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*rng.randf_range(.21,.45)
		var bone=Color(.84,.72,.48,.7)
		var off=(b-a).cross(Vector3.UP).normalized()*.018
		panel(a-off,a+off,b+off,b-off,bone)
		for point in [a,b]:box(point,Vector3(.059,.046,.048),bone)
	remains.texture=preload("res://noche/miliciano.png")
	remains.pixel_size=1.08/remains.texture.get_height()
	remains.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	remains.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	remains.position=Vector3(1.21,-DEPTH+.54,8.15)
	remains.rotation.y=-PI*.61
	add_child(remains)
	var stone_surface=surface
	surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in [[0.,.09,.0,.14,.12,.27],[0.,.086,-.14,.11,.095,.105],[0.,.062,-.213,.065,.044,.055]]:
		box(Vector3(row[0],row[1],row[2]),Vector3(row[3],row[4],row[5]),Color(.34,.27,.25,.7))
	for side in [-1,1]:
		box(Vector3(.048*side,.143,-.115),Vector3(.032,.051,.035),Color(.51,.32,.28,.7))
		box(Vector3(.054*side,.103,-.183),Vector3(.011,.013,.012),BULB)
		for z in [-.087,.085]:box(Vector3(side*.053,.024,z),Vector3(.038,.05,.058),STONE)
	for i in 9:box(Vector3(.048*sin(i*.46),.023,.139+i*.026),Vector3(.024,.018,.041),Color(.62,.31,.26,.7))
	var mesh=surface.commit()
	surface=stone_surface
	for i in 4:
		var rat=MeshInstance3D.new()
		rat.mesh=mesh
		rat.position=Vector3(.74 if i%2 else -.61,-DEPTH,5.1+i*3.4)
		rat.rotation.y=i*2.
		add_child(rat)
		rats.append(rat)

func _process(dt):
	if not is_visible_in_tree():return
	var camera=get_viewport().get_camera_3d()
	if not camera:return
	var eye=to_local(camera.global_position)
	var distance=eye.distance_to(remains.position)
	var brightness=.08+.84*(1.-smoothstep(1.1,4.7,distance))
	remains.modulate=Color(brightness,brightness*.86,brightness*.71)
	for i in rats.size():
		var rat=rats[i]
		var side=1. if i%2 else -1.
		var retreat=absf(eye.z-(5.1+i*3.4))<3.15 and eye.y<0.
		var goal=Vector3(side*(1.55 if retreat else .55),-DEPTH,5.1+i*3.4+(.95 if retreat else 0.))
		if rat.position.distance_to(goal)>.01:
			var d=goal-rat.position
			rat.rotation.y=atan2(-d.x,-d.z)
			rat.position=rat.position.move_toward(goal,dt*(2.45 if retreat else .29))
