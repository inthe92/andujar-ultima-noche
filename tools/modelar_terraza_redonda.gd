extends SceneTree
# Meshes compactas independientes de cámara. Generar con Godot headless.
var st:SurfaceTool
const BASE="res://noche/atrezzo/Terraza/"
const UP=Vector3.UP
func _initialize():
 for tipo in [0,1]:
  st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  if tipo==0:mesa()
  else:silla()
  st.generate_normals()
  st.index()
  var m=st.commit()
  m.resource_name="Mesa redonda metálica" if tipo==0 else "Silla monobloc blanca"
  var path=BASE+("MesaRedonda3D.res" if tipo==0 else "SillaMonobloc3D.res")
  var rc=ResourceSaver.save(m,path)
  print(path," · ",m.surface_get_array_len(0)," vértices · ",m.surface_get_array_index_len(0)/3," triángulos · ",rc)
  if rc!=OK:quit(1);return
 quit()
func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
 for v in [a,b,c]:
  st.set_color(col)
  st.add_vertex(v)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 tri(a,b,c,col);tri(a,c,d,col)
func tubo(perfil:Array,radios:Array,col:Color,seg:int=8):
 var anillos:Array=[]
 for i in perfil.size():
  var p:Vector3=perfil[i]
  var dir:Vector3=(perfil[mini(i+1,perfil.size()-1)]-perfil[maxi(i-1,0)]).normalized()
  var a=dir.cross(Vector3.RIGHT).normalized()
  if a.length_squared()<.01:a=dir.cross(Vector3.FORWARD).normalized()
  var b=dir.cross(a).normalized()
  var ar:Array[Vector3]=[]
  var rad:Vector2=radios[i]
  for j in seg:
   var theta=TAU*float(j)/seg
   ar.append(p+a*cos(theta)*rad.x+b*sin(theta)*rad.y)
  anillos.append(ar)
 for i in range(anillos.size()-1):
  for j in seg:
   var k=(j+1)%seg
   quad(anillos[i][j],anillos[i][k],anillos[i+1][k],anillos[i+1][j],col)
 for j in seg:
  var k=(j+1)%seg
  tri(perfil[0],anillos[0][k],anillos[0][j],col)
  tri(perfil[-1],anillos[-1][j],anillos[-1][k],col)
func disco(y0:float,y1:float,r0:float,r1:float,col:Color,seg:int=20):
 for i in seg:
  var a=TAU*i/seg;var b=TAU*(i+1)/seg
  var v=Vector3(cos(a),0,sin(a));var w=Vector3(cos(b),0,sin(b))
  quad(v*r0+UP*y0,w*r0+UP*y0,w*r1+UP*y1,v*r1+UP*y1,col)
  tri(UP*y1,w*r1+UP*y1,v*r1+UP*y1,col.lightened(.025))
  tri(UP*y0,v*r0+UP*y0,w*r0+UP*y0,col.darkened(.12))
func mesa():
 var aluminio=Color("#9a9d9c")
 var acero=Color("#7f8688")
 var borde=Color("#bec2bf")
 var goma=Color("#303332")
 # Acero satinado, tablero redondo con dos pequeños biseles.
 disco(.729,.748,.373,.395,acero,24)
 disco(.748,.764,.395,.395,borde,24)
 disco(.764,.775,.395,.383,aluminio,24)
 disco(.668,.729,.102,.127,acero,12)
 disco(.083,.668,.036,.035,aluminio,12)
 disco(.049,.103,.071,.056,acero,12)
 for angle in [0.,PI*.5,PI,PI*1.5]:
  var eje=Vector3(cos(angle),0,sin(angle))
  tubo([UP*.096, eje*.14+UP*.071,eje*.265+UP*.039,eje*.353+UP*.029],
   [Vector2(.035,.034),Vector2(.028,.026),Vector2(.024,.022),Vector2(.021,.017)],aluminio,8)
  var p=eje*.344
  tubo([p+UP*.005,p+UP*.023],[Vector2(.026,.023),Vector2(.026,.023)],goma,6)
func asiento():
 var p=Color("#c1c0b4")
 # Ocho lados, con cintura ligeramente recogida hacia el respaldo.
 var q=[Vector2(-.21,.17),Vector2(-.25,.10),Vector2(-.22,-.15),Vector2(-.14,-.205),Vector2(.14,-.205),Vector2(.22,-.15),Vector2(.25,.10),Vector2(.21,.17)]
 var anillos:Array=[]
 for row in [[.414,.94],[.431,1.],[.452,.97]]:
  var ring:Array[Vector3]=[]
  for v in q:ring.append(Vector3(v.x*row[1],row[0]+absf(v.x)*.028,v.y*row[1]))
  anillos.append(ring)
 for k in 2:
  for i in q.size():
   var j=(i+1)%q.size()
   quad(anillos[k][i],anillos[k][j],anillos[k+1][j],anillos[k+1][i],p.darkened(.07) if k==0 else p)
 for i in q.size():
  var j=(i+1)%q.size()
  tri(Vector3(0,.448,0),anillos[2][i],anillos[2][j],p)
  tri(Vector3(0,.414,0),anillos[0][j],anillos[0][i],p.darkened(.13))
func silla():
 var p=Color("#c4c4b8")
 var junta=Color("#b2b1a6")
 asiento()
 for signo in [-1.,1.]:
  var x=float(signo)
  # Patas de plástico macizo con sección más ancha junto al asiento.
  tubo([Vector3(x*.255,.012,.218),Vector3(x*.234,.16,.205),Vector3(x*.214,.414,.135)],
   [Vector2(.023,.026),Vector2(.025,.027),Vector2(.042,.035)],p,7)
  tubo([Vector3(x*.267,.012,-.239),Vector3(x*.243,.19,-.216),Vector3(x*.202,.43,-.163),
   Vector3(x*.228,.585,-.204),Vector3(x*.263,.704,-.247),Vector3(x*.247,.79,-.26)],
   [Vector2(.026,.025),Vector2(.029,.026),Vector2(.039,.032),Vector2(.038,.03),Vector2(.035,.028),Vector2(.033,.023)],p,7)
  # Brazo curvo ancho y bajo, una pieza de inyección.
  tubo([Vector3(x*.217,.432,.115),Vector3(x*.282,.533,.143),Vector3(x*.296,.602,.12),
   Vector3(x*.296,.621,.041),Vector3(x*.288,.622,-.11),Vector3(x*.252,.637,-.222)],
   [Vector2(.033,.03),Vector2(.032,.026),Vector2(.04,.021),Vector2(.043,.020),Vector2(.04,.021),Vector2(.031,.024)],p,7)
  # Travesaño corto visible bajo asiento.
  tubo([Vector3(x*.20,.40,-.15),Vector3(x*.215,.395,.13)],
   [Vector2(.019,.024),Vector2(.019,.024)],junta,6)
 # Respaldo arqueado y cinco ranuras pasantes, no textura pintada.
 var aro:Array[Vector3]=[]
 for j in 9:
  var t=-1.+float(j)*.25
  aro.append(Vector3(t*.252,.82-.049*t*t,-.244-.045*(1.-t*t)))
 var radio:Array=[]
 for j in aro.size():radio.append(Vector2(.032,.027))
 tubo(aro,radio,p.lightened(.015),8)
 var base:Array=[Vector3(-.199,.507,-.183),Vector3(0,.488,-.221),Vector3(.199,.507,-.183)]
 tubo(base,[Vector2(.025,.021),Vector2(.025,.022),Vector2(.025,.021)],junta,7)
 for j in 6:
  var t=-.82+float(j)*.328
  var cima=Vector3(t*.235,.797-.048*t*t,-.244-.045*(1.-t*t))
  tubo([Vector3(t*.172,.498,-.216+.025*absf(t)),
    Vector3(t*.195,.61,-.243+.015*absf(t)),Vector3(t*.215,.717,-.274+.027*absf(t)),cima],
   [Vector2(.020,.016),Vector2(.019,.017),Vector2(.020,.017),Vector2(.022,.016)],p,6)
