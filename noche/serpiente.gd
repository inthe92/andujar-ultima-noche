extends Node3D
const Pose=preload("res://noche/pose_serpiente.gd")
const UP=Vector3.UP
const SKIN=Color("2b5449")
const DARK=Color("163343")
const BLACK=Color("0c0714")
const SIDES=8
var mat=ShaderMaterial.new()
var body=ImmediateMesh.new()
var st=SurfaceTool.new()
var building_head=false
var coiled_body:MeshInstance3D
var skull:MeshInstance3D
var jaw:MeshInstance3D
var gullet:MeshInstance3D
var strands=[]
var previous=Transform3D.IDENTITY

func _ready():
	mat.shader=preload("res://noche/escamas.gdshader")
	mat.set_shader_parameter("skin",preload("res://noche/vibora.png"))
	mat.set_shader_parameter("palate",preload("res://noche/paladar.png"))
	mat.set_shader_parameter("ivory",preload("res://noche/marfil.png"))
	mat.set_shader_parameter("gloss",preload("res://noche/lengua.png"))
	part(self,body)
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	coil()
	coiled_body=part(self,st.commit())
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	building_head=true
	# Viper skull. Seven cross-sections taper from the venom glands to the snout.
	profile([[-1.95,.83,.03,1.03],[-.65,2.51,-.39,1.68],[.58,2.62,-.51,1.72],[1.68,1.97,-.39,1.29],[2.9,1.35,-.25,.78],[3.58,1.06,-.34,.49],[3.8,.7,-.27,.33]],SKIN)
	profile([[.28,1.94,-.66,-.34],[1.74,1.62,-.55,-.26],[3.36,1.13,-.45,-.22],[3.73,.65,-.4,-.23]],Color("75202a"))
	for s in [-1,1]:
		socket(s)
		lens(Vector3(.76*s,.113,3.76),Vector3(.148*s,.113,-.128),UP*.14,BLACK)
		for j in 3:
			var p=Vector3(s*(1.09+j*.106),-.076,3.46-.243*j)
			lens(p,Vector3(.073*s,.01,-.085),UP*.078,BLACK)
		fang(Vector3(1.07*s,-.27,3.08),Vector3(1.16*s,-1.37,3.19),Vector3(1.02*s,-2.34 if s>0 else -2.03,2.66),.297)
		for j in 3:
			if s<0 and j==1:continue
			var p=Vector3((1.32+.133*j)*s,-.32,2.44-.38*j)
			fang(p,p-UP*.24,p-UP*(.72-.11*j)-Vector3.BACK*.22,.116)
	# Curved mucosal folds on either side of the roof of the mouth.
	for i in 5:
		var z=1.72+i*.32
		var w=1.04-.077*i
		var y=-.54+.029*i
		for s in [-1,1]:
			strip(Vector3(0,y-.09,z),Vector3(w*s,y,z-.19),Vector3(w*s,y-.035,z-.117),Vector3(0,y-.14,z+.06),Color("ad4351"),2.)
	skull=part(self,st.commit())
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	throat()
	gullet=part(skull,st.commit())
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	profile([[-.87,1.58,-.88,-.39],[.36,1.87,-1.07,-.41],[1.76,1.37,-1.22,-.62],[3.,.84,-1.,-.58],[3.29,.49,-.82,-.6]],Color("88704b"))
	profile([[.3,1.45,-.7,-.39],[1.56,1.27,-.78,-.51],[2.98,.75,-.78,-.54],[3.22,.47,-.74,-.6]],Color("5d0e25"))
	for s in [-1,1]:
		var p=Vector3(.93*s,-.56,2.62)
		fang(p,p+UP*.21,p+UP*.46-Vector3.BACK*.09,.114)
	# A single rounded root splits into two narrow, curved lobes.
	var fork=Vector3(0,-.17,3.54)
	tube([Vector3(0,-.645,1.56),Vector3(0,-.315,2.1),Vector3(0,-.23,2.93),fork],[.16,.183,.143,.11],6,6.,0.,.61)
	for s in [-1,1]:
		tube([fork+Vector3.RIGHT*.052*s,Vector3(.158*s,-.16,3.98),Vector3(.25*s,-.21,4.46),Vector3(.408*s,-.34,4.97)],[.063,.054,.034,.006],5,6.,.61,1.)
	jaw=part(skull,st.commit())
	building_head=false
	# Thin tapered saliva filaments stretch with the jaw.
	for i in 2:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 3:
			var a=Vector3.RIGHT.rotated(UP,TAU*j/3.)
			var b=Vector3.RIGHT.rotated(UP,TAU*(j+1)/3.)
			var mid=UP*.46
			strip(a*.034,b*.034,mid+b*.01,mid+a*.01,Color("bad392"))
			strip(mid+a*.01,mid+b*.01,UP+b*.026,UP+a*.026,Color("cee9bb"))
		strands.append(part(skull,st.commit()))

func part(parent,mesh):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

# The eye, lip of the socket and surrounding scales share each boundary.
# Tangent increases towards the cheek, so both pupils look down the snout.
func socket(s):
	var center=Vector3(s*1.41,.684,2.43)
	var axis=Vector3(.779*s,0,-.627)
	var out=Vector3(.627*s,0,.779)
	var pole=center+out*.183
	var rim=[]
	var lid=[]
	var fold=[]
	var socket_edge=[]
	for j in 14:
		var theta=TAU*j/14.
		var u=cos(theta)
		var v=sin(theta)
		var top=maxf(v,0.)
		var h=v*(.244 if v<0 else .173)+.143*u
		rim.append(center+axis*.537*u+UP*h+out*.093)
		lid.append(center+axis*.58*u+UP*(h*1.24)+out*(.107+.027*top))
		fold.append(center+axis*.728*u+UP*(h*1.69+.043*top)+out*(.041+.095*top))
		socket_edge.append(center+axis*.934*u+UP*(h*2.12+.099*top)-out*.395)
	for j in rim.size():
		var upper=j>0 and j<=7
		face(pole,rim[j-1],rim[j],Color.WHITE,5.)
		strip(rim[j-1],rim[j],lid[j],lid[j-1],Color("100a11") if upper or s>0 else Color("662427"))
		strip(lid[j-1],lid[j],fold[j],fold[j-1],DARK if upper else SKIN,0.)
		strip(fold[j-1],fold[j],socket_edge[j],socket_edge[j-1],Color("3a6351") if upper else DARK,0.)

func throat():
	# Dark funnel behind the tongue. Outer ring extends beneath the gum.
	var prev=[]
	for row in [Vector3(.0,.0,.37),Vector3(.48,.36,1.19),Vector3(1.08,.67,1.54),Vector3(1.68,1.09,1.26)]:
		var ring=[]
		for j in 10:
			var a=TAU*j/10.
			ring.append(Vector3(row.x*cos(a),-.41+row.y*sin(a),row.z))
		if prev:
			for j in 10:
				if row.x<.5:face(prev[j],ring[j],ring[j-1],BLACK,4.)
				else:strip(prev[j-1],prev[j],ring[j],ring[j-1],BLACK,4.)
		prev=ring

func face(a,b,c,color,mode=-1.):
	var normal=(b-a).cross(c-a).normalized()
	st.set_normal(normal)
	st.set_uv2(Vector2(maxf(0.,mode),float(building_head and mode==0.)))
	st.set_color(color)
	for v in [a,b,c]:
		var uv=Vector2(v.x,v.y)
		if absf(normal.y)>.72:uv=Vector2(v.x,v.z)
		elif absf(normal.x)>.72:uv=Vector2(v.z,v.y)
		if mode==5.:
			var u=(absf(v.x)-1.41)*.779-(v.z-2.43)*.627
			st.set_uv(Vector2(u+.048,v.y-.675)/.388)
		elif mode==4.:st.set_uv(Vector2(.5+v.x*.29,.5-(v.y+.41)*.46))
		elif mode==2.:st.set_uv(Vector2(v.x*.29+.5,v.z*.31+v.y*.26))
		else:st.set_uv(uv*3.1+Vector2(0,24.) if mode==0. else Vector2(0,mode))
		st.add_vertex(v)

func strip(a,b,c,d,color,mode=-1.):
	face(a,b,c,color,mode)
	face(a,c,d,color,mode)

func lens(p,x,y,color,mode=-1.):
	strip(p-x,p-y,p+x,p+y,color,mode)

func profile(rows,tint):
	var prev=[]
	for row in rows:
		var z=row[0]
		var w=row[1]
		var low=row[2]
		var high=row[3]
		var ring=[]
		for pt in [Vector2(-.66,0),Vector2(.66,0),Vector2(1,.24),Vector2(.92,.67),Vector2(.53,.96),Vector2(0,1),Vector2(-.53,.96),Vector2(-.92,.67),Vector2(-1,.24)]:
			ring.append(Vector3(pt.x*w,lerpf(low,high,pt.y),z))
		var mode=2. if tint.r>tint.g*2. else 0.
		for j in ring.size():
			if prev:
				var col=tint.darkened(.42) if j==1 else tint
				strip(prev[j-1],prev[j],ring[j],ring[j-1],col,mode)
			else:face(ring[j],ring[j-1],Vector3(0,(low+high)*.5,z),tint,mode)
		prev=ring
	var last=rows[-1]
	for j in prev.size():face(prev[j-1],prev[j],Vector3(0,(last[2]+last[3])*.5,last[0]),tint,2. if tint.r>tint.g*2. else 0.)

func fang(a,b,c,r):
	if r<.2:
		tube([a,b,c],[r,r*.61,.003],3,3.)
		return
	var root=a.lerp(b,.25)+Vector3.BACK*r*.13
	var middle=a.lerp(b,.63)+Vector3.BACK*r*.19
	var tip=b.lerp(c,.52)+Vector3.BACK*r*.21
	tube([a,root,middle,b,tip,c],[r,r*.96,r*.82,r*.61,r*.32,.006],8,3.)

# Longitudinal UVs follow the bend. Duplicate the seam to avoid wrapping
# the whole photograph around the last facet. Only generated once.
func tube(path,radii,sides,material,start=0.,finish=1.):
	var prev=[]
	var before=start
	for j in path.size():
		var axis=(path[mini(j+1,path.size()-1)]-path[maxi(j-1,0)]).normalized()
		var radial=axis.cross(Vector3.RIGHT).normalized()
		var ring=[]
		var along=lerpf(start,finish,float(j)/(path.size()-1))
		for i in sides+1:
			var u=TAU*i/sides
			var normal=radial.rotated(axis,u)
			ring.append(path[j]+normal*radii[j])
			if i==0 or not prev:continue
			var verts=[prev[i-1],prev[i],ring[i],ring[i-1]]
			st.set_normal((verts[1]-verts[0]).cross(verts[3]-verts[0]).normalized())
			st.set_uv2(Vector2(material,0.))
			st.set_color(Color.WHITE)
			for k in [0,1,2,0,2,3]:
				var side=i if k==1 or k==2 else i-1
				st.set_uv(Vector2(float(side)/sides,along if k>=2 else before))
				st.add_vertex(verts[k])
		prev=ring
		before=along

func coil():
	var prev=[]
	for i in 15:
		var u=i/14.
		var a=u*TAU*1.32+.34
		var radial=Vector3.RIGHT.rotated(UP,a)
		var p=radial*(1.35+5.35*u)+UP*(1.38-1.22*u*u)
		p+=Vector3(2.3,0,-1.45)*smoothstep(0.,.5,u)
		p+=Vector3(-2.,.61,0)*smoothstep(.88,1.,u)
		var ring=[]
		for j in 6:
			var r=TAU*j/6.
			ring.append(p+(radial*cos(r)+UP*sin(r))*(1.64-1.61*u*u))
		if prev:
			for j in 6:strip(prev[j-1],prev[j],ring[j],ring[j-1],SKIN if j<4 else DARK,0.)
		prev=ring

func neck(m,h):
	body.clear_surfaces()
	body.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var f=Pose.facing(m)
	var spine=Pose.spine(m,h)
	# Tilt smooth belly normals with the animated spine, retaining flat facets on the back.
	var fronts=[]
	for i in spine.size():
		var tangent=spine[mini(i+1,spine.size()-1)]-spine[maxi(i-1,0)]
		fronts.append(f.x.cross(tangent).normalized())
	var prev=[]
	for i in spine.size():
		var ring=[]
		for j in SIDES:
			var a=TAU*(j-4.)/SIDES
			ring.append(spine[i]-m.PIT+f.x*sin(a)*Pose.RADII[i]+f.z*cos(a)*Pose.DEPTH[i])
		if prev:
			for j in SIDES:
				var k=(j+1)%SIDES
				var verts=[prev[j],prev[k],ring[k],ring[j]]
				for ix in [0,1,2,0,2,3]:
					if ix==0 and j!=3 and j!=4:
						body.surface_set_normal((verts[1]-verts[0]).cross(verts[2]-verts[0]).normalized())
					var uv=Vector2((j+int(ix==1 or ix==2))*3.,(i-1+int(ix>=2))*4.)
					var belly=j==3 or j==4
					if belly:
						var front=fronts[i-1+int(ix>=2)]
						body.surface_set_normal(front.rotated(UP,(uv.x-12.)*.24))
					body.surface_set_uv2(Vector2(1,0))
					body.surface_set_uv(Vector2(uv.x,-3.-uv.y) if belly else uv)
					body.surface_set_color(Color("897355") if belly else (SKIN if j>=2 and j<=5 else DARK))
					body.surface_add_vertex(verts[ix])
		prev=ring
	body.surface_end()

func animate(m,lift):
	var t=Pose.age(m)
	var h=Pose.head(m,t)
	position=m.PIT+Vector3.DOWN*Pose.HEIGHT*(1.-lift)
	if h!=previous:
		neck(m,h)
		skull.transform=Transform3D(h.basis,h.origin-m.PIT)
		previous=h
	var gape=smoothstep(.03,.58,t)*(1.-smoothstep(.88,1.42,t))
	if m.entrance>0.:
		var reveal=m.INTRO-m.entrance
		gape=smoothstep(2.,2.55,reveal)*(1.-smoothstep(2.58,2.8,reveal))
		gape+=smoothstep(3.35,3.98,reveal)*(1.-smoothstep(4.28,5.1,reveal))
	jaw.rotation.x=.43+.42*gape
	var retract=smoothstep(.22,.53,t)*(1.-smoothstep(1.02,1.48,t))
	var flick=sin(t*32.)*smoothstep(.0,.08,t)*(1.-smoothstep(.19,.42,t))
	mat.set_shader_parameter("fork_motion",Vector2(retract,flick))
	gullet.rotation.x=jaw.rotation.x*.5
	for i in strands.size():
		var a=Vector3(-1.3,-.54,2.51) if i==0 else Vector3(1.38,-.6,2.13)
		var b=jaw.transform*(Vector3(-.77,-.47,2.69) if i==0 else Vector3(1.1,-.49,2.06))
		var delta=b-a
		var rot=Basis(Quaternion(UP,delta.normalized()))
		strands[i].transform=Transform3D(Basis(rot.x,delta,rot.z),a)
	mat.set_shader_parameter("flash",clampf(m.boss.flash*4.,0.,.58))
