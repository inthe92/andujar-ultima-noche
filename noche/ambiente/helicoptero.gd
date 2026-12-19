extends Node3D
# El morro apunta a +X. Una malla para el fuselaje y otra por rotor.
var main
var tail
var beacon
var builder
const HULL=Color("14583f")
const DARK=Color("131a2d")
const LIGHT=Color("dddcc9")
const GLASS=Color("3383a7")
const STRIPE=Color("eab442")

func begin_mesh():
 builder=SurfaceTool.new()
 builder.begin(Mesh.PRIMITIVE_TRIANGLES)

func quad(a,b,c,d,col):
 builder.set_color(col)
 for point in [a,b,c,a,c,d]:builder.add_vertex(point)

func finish_mesh():
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.disable_fog=true
 var part=MeshInstance3D.new()
 part.mesh=builder.commit()
 part.material_override=mat
 part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(part)
 return part

func ring(x,y,h,w):
 var points=[]
 for p in [Vector2(-.66,1),Vector2(.66,1),Vector2(1,.49),Vector2(1,-.55),Vector2(.66,-1),Vector2(-.66,-1),Vector2(-1,-.55),Vector2(-1,.49)]:
  points.append(Vector3(x,y+p.y*h,p.x*w))
 return points

func hull(sections,col):
 var prev=[]
 for s in sections:
  var next=ring(s[0],s[1],s[2],s[3])
  if prev:
   for j in 8:
    var k=(j+1)%8
    var tint=col.darkened([0.,.12,.22,.46,.64,.46,.22,.12][j])
    quad(prev[j],next[j],next[k],prev[k],tint)
  prev=next

func painted(sections,band):
 var prev=[]
 for section in sections:
  var next=ring(section[0],section[1],section[2],section[3])
  if prev:
   for j in 8:
    var k=(j+1)%8
    builder.set_uv(Vector2(band,[1.05,1.,1.,.88,.8,.88,1.,1.][j]))
    quad(prev[j],next[j],next[k],prev[k],Color.WHITE)
  prev=next

func blade(radius,chord):
 var part=MeshInstance3D.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2.ONE*radius*2.
 part.mesh=plane
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/ambiente/rotor.gdshader")
 mat.set_shader_parameter("chord",chord)
 part.material_override=mat
 part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(part)
 return part

func _init():
 begin_mesh()
 painted([[-3,.26,.08,.08],[-1.95,.1,.91,.85],[-1.45,0,1.08,1.1],[-1.29,0,1.08,1.1],[.28,0,1.08,1.1],[.48,0,1.08,1.1],[1.68,-.08,.94,1.],[2.65,-.27,.53,.74],[3.1,-.42,.09,.08],[3.12,-.42,0,0]],0.)
 painted([[-8.3,1,0,0],[-8.,1,.16,.15],[-3,.35,.42,.4],[-1.8,.26,.56,.52]],1.)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://noche/ambiente/pintura.gdshader")
 paint.set_shader_parameter("livery",preload("res://noche/ambiente/guardia.png"))
 finish_mesh().material_override=paint
 begin_mesh()
 hull([[-2.2,1.,0,0],[-1.84,1.,.36,.74],[.45,1.1,.38,.7],[1.2,1.,0,0]],HULL)
 quad(Vector3(-8.1,.4,0),Vector3(-8.45,2.7,0),Vector3(-7.93,2.7,0),Vector3(-7.25,.84,0),LIGHT)
 for j in 3:
  var high=[2.7,2.54,2.22][j]
  var low=[2.54,2.22,2.06][j]
  for side in [-.012,.012]:
   quad(Vector3(-8.45+(2.7-high)*.15,high,side),Vector3(-7.93+(2.7-high)*.36,high,side),Vector3(-7.93+(2.7-low)*.36,low,side),Vector3(-8.45+(2.7-low)*.15,low,side),Color("ffc636") if j==1 else Color("db2326"))
 for sign_ in [-1,1]:
  var z=sign_*1.11
  quad(Vector3(-1.9,-1.65,z),Vector3(2,-1.65,z),Vector3(2.26,-1.51,z),Vector3(-1.9,-1.51,z),LIGHT)
  for x in [-1.,1.24]:
   quad(Vector3(x,-.87,z*.68),Vector3(x+.14,-.87,z*.68),Vector3(x+.14,-1.6,z),Vector3(x,-1.6,z),LIGHT)
  quad(Vector3(-.12,1.,z*.09),Vector3(.12,1.,z*.09),Vector3(.12,1.86,z*.09),Vector3(-.12,1.86,z*.09),LIGHT)
  quad(Vector3(-7.1,1,0),Vector3(-6.48,1,0),Vector3(-6.7,1,z*1.5),Vector3(-7.25,1,z*1.5),HULL)
 finish_mesh()
 main=blade(6.32,.038)
 main.position.y=1.84
 tail=blade(1.05,.086)
 tail.position=Vector3(-7.86,1.42,-.26)
 tail.rotation.x=PI*.5
 begin_mesh()
 hull([[-.24,0,0,0],[0,0,.24,.24],[.24,0,0,0]],Color(3,.09,.04))
 beacon=finish_mesh()
 beacon.position=Vector3(-8.2,2.72,0)
 begin_mesh()
 hull([[1.46,-.97,0,0],[1.8,-.97,.23,.28],[2.11,-.97,0,0]],Color(3,3,2))
 finish_mesh()

func spin(t):
 main.rotation.y=t*10.4
 tail.basis=Basis(Vector3.RIGHT,PI*.5)*Basis(Vector3.UP,t*15.3)
 beacon.visible=fmod(t,1.2)<.21
