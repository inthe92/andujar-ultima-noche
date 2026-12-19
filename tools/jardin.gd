extends SceneTree
# Bake the whole prop into one indexed, vertex-coloured draw.
var st=SurfaceTool.new()
const UP=Vector3.UP
const STONE="b38c70"
const RIM="dcbf97"
const BRONZE="50807a"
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

func statue():
 for row in [[0.,1.62,.14],[.14,1.4,.15],[.29,1.2,.11],[.4,1.03,.91],[1.31,1.15,.09],[1.4,1.27,.13],[1.53,1.14,.08]]:
  block(0,row[0],0,row[1],row[2],row[1],STONE if row[2]>.12 else RIM)
 block(0,.62,-.52,.62,.44,.036,GOLD)
 block(0,.65,-.545,.56,.38,.023,"423b39")
 for i in 4:block(0,.75+i*.056,-.56,.36-i*.024,.012,.01,GOLD)
 for s in [-1,1]:
  var foot=Vector3(.21*s,1.64,.075*s)
  block(foot.x,1.61,foot.z-.063,.16,.1,.33,BRONZE)
  taper(foot,Vector3(.135*s,2.38,0),.079,.145,BRONZE)
  var shoulder=Vector3(.274*s,3.,0)
  var elbow=Vector3(.4*s,2.73,-.125)
  var hand=Vector3(.36*s,2.59,-.34)
  taper(shoulder,elbow,.133,.084,BRONZE)
  taper(elbow,hand,.09,.06,GOLD)
  taper(hand,hand+UP*.11,.08,.066,BRONZE)
  for i in 11:
   var tip=Vector3(s*(.55+.035*i),2.13+i*.156,.29)
   var joint=Vector3(s*(.62+.023*i),2.94+i*.073,.24)
   taper(Vector3(.18*s,2.8,.14),joint,.102,.069,BRONZE,6)
   taper(joint,tip,.084,.013,"64968a" if i%2 else BRONZE,5)
  taper(shoulder-UP*.09,shoulder+UP*.08,.16,.1,GOLD)
 for row in [[2.24,2.65,.4,.21,BRONZE],[2.65,2.72,.24,.25,GOLD],[2.72,3.04,.22,.364,BRONZE],[3.04,3.14,.355,.107,BRONZE],[3.14,3.22,.104,.1,BRONZE],[3.22,3.42,.112,.166,"789787"],[3.42,3.54,.18,.1,BRONZE]]:
  taper(UP*row[0],UP*row[1],row[2],row[3],row[4],10,.81)
 block(0,3.29,-.13,.036,.083,.045,BRONZE)
 for s in [-1,1]:block(s*.064,3.355,-.132,.059,.02,.018,"263a35")
 taper(Vector3(.36,2.51,-.34),Vector3(.19,1.65,-.47),.071,.009,"a2b9ae",4)
 block(.36,2.49,-.34,.31,.05,.058,GOLD)
 for y in [.18,.37,1.31,1.49]:
  var span=1.38 if y<.3 else 1.21
  block(0,y,0,span,.032,span,"765749")
 for i in 6:
  var a=i*TAU/6.
  var d=Vector3.RIGHT.rotated(UP,a)
  taper(d*.225+UP*2.65,d*.36+UP*2.28,.018,.024,GOLD,4)
 save_prop("Arcangel")

func _initialize():
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 bench()
 fountain()
 statue()
 quit()
