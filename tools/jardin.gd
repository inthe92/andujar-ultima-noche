extends SceneTree
# Bake the whole prop into one indexed, vertex-coloured draw.
var st=SurfaceTool.new()
const UP=Vector3.UP
const STONE="b38c70"
const RIM="dcbf97"
const GOLD="c99653"

func face(a,b,c,ink):
 var n=(b-a).cross(c-a).normalized()
 var light=.41+.43*n.dot(Vector3(-.6,.7,-.4).normalized())+.08*sin((a.x+b.y+c.z)*80.)
 st.set_color(Color(ink)*Color(light,light,light+.07))
 for p in [a,b,c]:st.add_vertex(p)

func taper(a,b,w,r,ink,sides=8,depth=1.,lobes=0.):
 var y=a.direction_to(b)
 var x=Vector3.RIGHT if absf(y.x)<.001 else y.cross(Vector3.BACK).normalized()
 var z=x.cross(y)
 for i in sides:
  var corners=[]
  for j in [i,i+1]:
   var t=(j+.5)*TAU/sides
   var d=(x*cos(t)+z*sin(t)*depth)*(1.+lobes*cos(8*t))
   corners.append(a+d*w)
   corners.append(b+d*r)
  var q=corners
  face(q[0],q[1],q[3],ink)
  face(q[0],q[3],q[2],ink)
  face(a,q[0],q[2],ink)
  face(b,q[3],q[1],ink)

func block(x,y,z,w,h,d,ink):
 var a=Vector3(x,y,z)
 taper(a,a+UP*h,w*.7071,w*.7071,ink,4,d/w)

func save_prop(title):
 st.index()
 var mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mesh.surface_set_material(0,mat)
 print(title," ",mesh.get_aabb())
 ResourceSaver.save(mesh,"res://noche/objetos/"+title+".res",ResourceSaver.FLAG_COMPRESS)
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)

func bench():
 for i in 5:
  block(0,.438,-.22+i*.109,1.88,.048,.095,"b4713e" if i%2 else "945031")
 for i in 3:block(0,.58+i*.12,.25+i*.025,1.88,.104,.045,"b97449")
 for sign_ in [-1,1]:
  var x=.72*sign_
  for z in [-.2,.2]:
   taper(Vector3(x,0,z),Vector3(x,.46,z*.68),.054,.035,"385451")
   block(x,0,z,.14,.035,.15,"303d40")
  block(x,.38,0,.09,.06,.56,"414548")
  taper(Vector3(x,.26,.17),Vector3(x,.95,.32),.041,.033,"425451")
  taper(Vector3(x,.48,-.17),Vector3(x,.68,-.17),.03,.03,"475955")
  block(x,.68,.03,.063,.046,.45,"765b43")
  for i in 3:block(x,.61+i*.12,.221+i*.025,.026,.026,.018,GOLD)
 save_prop("BancoForja")

func fountain():
 var low=0.
 for row in [[.12,1.72,1.72,STONE],[.25,1.6,1.53,RIM],[.57,1.52,1.63,STONE],[.66,1.66,1.66,RIM],[.675,1.49,1.49,"397c97"],[.92,.52,.33,STONE],[1.18,.32,.24,RIM],[1.48,.29,1.02,STONE],[1.57,1.04,1.04,RIM],[1.59,.94,.94,"59889d"],[1.87,.29,.16,STONE],[2.12,.16,.24,RIM],[2.36,.22,.69,STONE],[2.45,.7,.71,RIM],[2.47,.65,.65,"578598"],[2.75,.19,.12,STONE],[2.94,.13,.22,RIM],[3.22,.22,.015,STONE]]:
  taper(UP*low,UP*row[0],row[1],row[2],row[3],48 if row[2]>.6 else 12,1.,.064 if row[2]>.6 else 0.)
  low=row[0]
 for i in 8:
  var d=Vector3.RIGHT.rotated(UP,i*TAU/8.)
  for row in [[2.46,.65,1.59,.89],[1.59,1.01,.68,1.37]]:
   var prev=d*row[1]+UP*row[0]
   for j in range(1,5):
    var t=j*.25
    var p=d*lerpf(row[1],row[3],t)+UP*lerpf(row[0],row[2],t*t)
    taper(prev,p,.021,.017,"90ebff",4)
    prev=p
 save_prop("FuenteBarroca")

func _initialize():
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 bench()
 fountain()
 quit()
