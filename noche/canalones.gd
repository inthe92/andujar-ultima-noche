@tool
extends RefCounted
# Canalón semicircular abierto, bajantes, codos, abrazaderas y conducciones de servicio.
# Misma métrica y lotes de Ciudad que el resto de la arquitectura.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const SKINS={"casas":0,"comercio":1,"galeria":2,"tienda":3,"colegio":4,"convento":5,"central":6,"cafe":7,"aulas":0,"asilo":0}
var ciudad
var nivel
func preparar(c,l):
 ciudad=c;nivel=l;nivel.canalones.clear()
 var m=ShaderMaterial.new()
 m.shader=preload("res://noche/canalones.gdshader")
 m.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 m.set_shader_parameter("heat",ciudad.heat)
 m.set_shader_parameter("noche_cine",1.)
 ciudad.material["canalon"]=m
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 ciudad.quad("canalon",a,b,c,d,FULL,col)
func tubo(puntos:Array,radio:float,referencia:Vector3,col:Color,lados:int=8,cerrado:bool=false):
 if puntos.size()<2:return
 var anillos:Array=[]
 for i in puntos.size():
  var p:Vector3=puntos[i]
  var eje:Vector3=(puntos[mini(i+1,puntos.size()-1)]-puntos[maxi(i-1,0)]).normalized()
  if eje.length_squared()<.01:eje=UP
  var x=(referencia-eje*referencia.dot(eje)).normalized()
  if x.length_squared()<.01:x=eje.cross(Vector3.RIGHT).normalized()
  if x.length_squared()<.01:x=eje.cross(Vector3.FORWARD).normalized()
  var z=eje.cross(x).normalized()
  var aro:Array[Vector3]=[]
  for j in lados:
   var a=TAU*float(j)/lados
   aro.append(p+radio*(x*cos(a)+z*sin(a)))
  anillos.append(aro)
 for i in range(anillos.size()-1):
  for j in lados:
   var k=(j+1)%lados
   quad(anillos[i][j],anillos[i][k],anillos[i+1][k],anillos[i+1][j],col)
 if cerrado:
  for j in lados:
   var k=(j+1)%lados
   quad(puntos[0],anillos[0][j],anillos[0][k],anillos[0][k],col.darkened(.24))
   quad(puntos[-1],anillos[-1][k],anillos[-1][j],anillos[-1][j],col.darkened(.24))
func junta_oxidada(col:Color)->Color:
 return Color(col.r,col.g,col.b,.37)
func color_metal(skin:String,p:Vector3)->Color:
 var fpos=absf(sin(p.x*.192+p.z*.391))
 if skin=="central" or skin=="aulas":return Color("84898b")
 if fpos>.73:return Color("7a6857")
 if fpos>.38:return Color("6c777c")
 return Color("514c45")
func canal(a:Vector3,b:Vector3,n:Vector3,h:float,col:Color):
 var u=a.direction_to(b)
 var p=a+UP*(h-.26)+n*.218
 var q=b+UP*(h-.30)+n*.218
 var r=.121
 # Perfil de media caña. Dos superficies y borde tubular, abertura arriba.
 for i in 8:
  var t0=PI*float(i)/8.
  var t1=PI*float(i+1)/8.
  var d0=r*(n*cos(t0)-UP*sin(t0))
  var d1=r*(n*cos(t1)-UP*sin(t1))
  quad(p+d0,q+d0,q+d1,p+d1,col)
  var e0=d0*.88
  var e1=d1*.88
  quad(p+e1,q+e1,q+e0,p+e0,col.darkened(.22))
  for x in [p,q]:
   quad(x+d0,x+e0,x+e1,x+d1,col.darkened(.10))
 for lado in [-1.,1.]:
  tubo([p+n*r*lado,q+n*r*lado],.018,UP,col.lightened(.08),6,false)
 # Abrazaderas/soportes cortos bajo la media caña, sin piezas flotantes.
 var count=maxi(1,ceili(p.distance_to(q)/2.75))
 for i in count:
  var at=p.lerp(q,(float(i)+.5)/count)
  tubo([at-n*.163-UP*.065,at-n*.05-UP*.122,at+n*.046-UP*.132],.019,u,junta_oxidada(col.darkened(.24)),6)
 nivel.canalones.append({"tipo":"canal","a":a,"b":b,"h":h,"puntos":[p,q]})
func abrazadera(p:Vector3,n:Vector3,u:Vector3,col:Color,r:float):
 tubo([p-UP*.024,p+UP*.024],r*1.16,u,junta_oxidada(col.lightened(.15)),8)
 # Patilla que la fija al muro.
 tubo([p-n*r,p-n*.12],.017,u,junta_oxidada(col.darkened(.08)),6)
func bajante(p:Vector3,n:Vector3,u:Vector3,h:float,skin:int,col:Color,pilar:bool=false):
 var salida=.17
 var radio=.068
 var off=.149
 var puntos:Array=[p+UP*(h-.37)+n*.218,p+UP*(h-.49)+n*.218,p+UP*(h-.65)+n*off]
 var niveles=[]
 # Los nuevos balcones se sitúan en vanos reales y dejan libre el borde del paño.
 if pilar:
  puntos.append_array([p+UP*4.07+n*off,p+UP*3.86+n*.357,p+UP*3.58+n*.357])
  off=.357
 puntos.append_array([p+UP*.40+n*off,p+UP*.23+n*(off+.04),p+UP*.17+n*(off+salida)])
 tubo(puntos,radio,u,col)
 # Collar del colector y abrazaderas en tramos rectos.
 tubo([p+UP*(h-.49)+n*.218,p+UP*(h-.40)+n*.218],radio*1.19,u,junta_oxidada(col.lightened(.12)),8)
 for y in range(1,ceili(h-1.),2):
  var y_=float(y)+.12
  var skip=false
  for par in niveles:
   if abs(y_-float(par[0]))<.42:skip=true
  if pilar and abs(y_-3.85)<.5:skip=true
  if skip:continue
  var zz=.357 if pilar and y_<3.58 else .149
  abrazadera(p+UP*y_+n*zz,n,u,col,radio)
 # Boca oscura y reborde del desagüe, no tubería de atrezo plana.
 var end:Vector3=puntos[-1]
 var dir=(end-puntos[-2]).normalized()
 tubo([end-dir*.025,end+dir*.025],radio*1.10,u,junta_oxidada(col.lightened(.10)),8,true)
 nivel.canalones.append({"tipo":"bajante","base":p,"n":n,"h":h,"puntos":puntos,"pilar":pilar,"panel":skin})
func servicio(p:Vector3,n:Vector3,u:Vector3,col:Color):
 # Conducción fina y discreta de acometida junto al borde de la fachada.
 var a=p+UP*.48+n*.105
 var b=p+UP*2.15+n*.105
 var c=b+u*.16
 var d=c+u*.47
 var points=[a,b-UP*.12,b,c,d,d-n*.095]
 tubo(points,.026,u,col.lightened(.12),6)
 for y in [.85,1.67]:
  tubo([p+UP*y+n*.105-UP*.016,p+UP*y+n*.105+UP*.016],.036,u,col.darkened(.15),6)
 nivel.canalones.append({"tipo":"servicio","base":p,"n":n,"h":2.15,"puntos":points})
func fachada(a:Vector3,b:Vector3,h:float,skin:String,title:String):
 if not SKINS.has(skin) or h<4.2:return
 var w=a.distance_to(b)
 if w<2.8:return
 var u=a.direction_to(b);var n=u.cross(UP)
 var col=color_metal(skin,(a+b)*.5)
 canal(a+u*.12,b-u*.12,n,h,col)
 if skin=="colegio" and title=="CAPITÁN CORTÉS":
  for s in nivel.soportales:
   if not s.a.is_equal_approx(a):continue
   for i in [2,5,9,12]:
    var point:Vector3=s.pilares[i]+n*.055
    bajante(point,n,u,h,4,col,true)
  return
 var amount=maxi(1,roundi(w/10.))
 var span=w/amount
 for i in amount:
  var panel:int=SKINS[skin]
  if skin in ["tienda","comercio","galeria"] and i%2:panel=3 if panel!=3 else 2
  # Las bajantes recorren el extremo ciego de cada paño, nunca el centro de un escaparate.
  # Los toldos corridos de cafetería solo tienen bajantes en los dos extremos.
  if skin=="cafe" and amount>1 and i>0 and i<amount-1:continue
  var x=i*span+.20
  if (skin=="cafe" and i==amount-1) or i==amount-1 and amount>1:x=(i+1)*span-.20
  var p=a+u*x
  bajante(p,n,u,h,panel,col)
  if skin in ["comercio","tienda","central","aulas"] and absf(sin(p.x*.27+p.z*.13))>.64:
   servicio(p+u*(.24 if x<w*.5 else -.24),n,u,col.darkened(.10))
