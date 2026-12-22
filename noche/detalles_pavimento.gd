@tool
extends RefCounted

# Detalles de calzada transitables: son únicamente geometría decorativa
# sobre los paños de pavimento existentes. No modifican el índice de colisión.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const PEATONALES=["OLLERÍAS","ARCO DE CORREOS"]
const ASFALTO=["HOYO","TRUCO","VALENCIANA"]
const PLAZAS=["PLAZA DE LA CONSTITUCIÓN","PLAZA DE ESPAÑA"]
const MATERIALES=["detalle_tapa","detalle_rejilla","detalle_pintura","detalle_bordillo"]
var ciudad
var nivel
var puestos:Array[Vector3]=[]
var recuento:Dictionary={}
var cruces:Dictionary={}
var bordillos_por_calle:Dictionary={}
var detalles:Array=[]

func preparar(c,l):
 ciudad=c;nivel=l
 puestos.clear();detalles.clear();recuento.clear();cruces.clear();bordillos_por_calle.clear()
 for i in MATERIALES.size():
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://noche/detalles_pavimento.gdshader")
  mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
  mat.set_shader_parameter("heat",ciudad.heat)
  mat.set_shader_parameter("noche_cine",1.)
  mat.set_shader_parameter("tipo",i)
  ciudad.material[MATERIALES[i]]=mat

func libre(p:Vector3,r:float,gap:float)->bool:
 if nivel.blocked(p,r):return false
 for fire in nivel.fires:
  if p.distance_to(fire[0])<2.0+r:return false
 for f in nivel.fountains:
  if p.distance_to(f)<2.1+r:return false
 for f in puestos:
  if p.distance_to(f)<gap:return false
 return true

func altura(p:Vector3,u:Vector3,a:float,b:float)->float:
 var n=u.cross(UP)
 var high=nivel.cota_objeto(p)
 for i in [-1.,1.]:
  for j in [-1.,1.]:
   high=maxf(high,nivel.cota_objeto(p+u*a*i+n*b*j))
 return high+.008

func plano(tex:String,p:Vector3,u:Vector3,w:float,d:float,color:Color):
 var ang=atan2(u.z,u.x)
 ciudad.horizontal(tex,Vector3(p.x,altura(p,u,w*.5,d*.5),p.z),w,d,ang,FULL,color)

func sumar(tipo:String,p:Vector3):
 recuento[tipo]=int(recuento.get(tipo,0))+1
 puestos.append(p)
 detalles.append({"tipo":tipo,"p":p})

func tapa(p:Vector3,u:Vector3):
 if not libre(p,.46,4.0):return
 plano("detalle_tapa",p,u,.79,.79,Color("636665"))
 sumar("alcantarillas",p)

func rejilla(p:Vector3,u:Vector3):
 if not libre(p,.44,2.4):return
 plano("detalle_rejilla",p,u,.67,.34,Color("636868"))
 sumar("rejillas",p)

func bordillo(p:Vector3,u:Vector3,n:Vector3):
 if not libre(p,.50,2.0):return
 # Mancha irregular de la rotura sobre la arista y tres esquirlas de
 # geometría de 1-3 cm encima de la calzada. No hay cajas físicas.
 plano("detalle_bordillo",p,u,.52,.14,Color("605b52"))
 for i in 3:
  var q=p+u*(float(i)*.12-.12)-n*(.095+float(i%2)*.07)
  var w=.05+.018*float(i)
  var r=u.rotated(UP,.40+float(i)*.48)
  var h=altura(q,r,w,w)
  var xa=r*w*.5
  var xb=r.cross(UP)*w*.36
  var a=Vector3(q.x,h,q.z)-xa-xb
  var b=Vector3(q.x,h,q.z)+xa-xb
  var d=Vector3(q.x,h,q.z)-xa+xb
  var v=Vector3(q.x,h+.019+float(i)*.004,q.z)
  var col=Color("aba18c").darkened(float(i)*.075)
  ciudad.quad("detalle_bordillo",a,b,v,v,FULL,col)
  ciudad.quad("detalle_bordillo",b,b+xb*2.,v,v,FULL,col)
  ciudad.quad("detalle_bordillo",d,a,v,v,FULL,col)
  ciudad.quad("detalle_bordillo",b+xb*2.,d,v,v,FULL,col)
 sumar("bordillos",p)

func cebra(p:Vector3,u:Vector3,w:float)->bool:
 var n=u.cross(UP)
 # Ningún tramo va contra las cajas físicas ni pisa fuentes/hogueras.
 for i in range(-3,4):
  if not libre(p+n*float(i)*.47,.36,1.35):return false
 for j in range(-3,4):
  plano("detalle_pintura",p+n*float(j)*.63,u,1.88,.37,Color("c4bdab"))
 sumar("pasos_peatonales",p)
 return true

func marca(p:Vector3,u:Vector3,n:Vector3):
 if not libre(p,.44,1.8):return
 plano("detalle_pintura",p,u,1.16,.085,Color("b8a05a"))
 sumar("marcas_laterales",p)

func construir():
 var indice=0
 for line in nivel.road:
  var nombre:String=line[0]
  if nombre not in PEATONALES and nombre not in ASFALTO and nombre not in PLAZAS:continue
  var a:Vector3=nivel.v(line[1]);var b:Vector3=nivel.v(line[2])
  var u=a.direction_to(b);var n=u.cross(UP);var d=a.distance_to(b)
  if d<6.:continue
  var w=6.5 if nombre=="OLLERÍAS" else 4.7
  # Tapas de acceso: 18 m de cadencia, alternancia del lado del eje.
  var count=maxi(1,floori(d/18.))
  for i in count:
   var p=a+u*(d*(float(i)+.5)/count)+n*(.46 if (i+indice)%2==0 else -.72)
   tapa(p,u)
  if nombre in PLAZAS:
   indice+=1
   continue
  # Sumideros paralelos a bordillo, ligeramente hacia la calzada.
  for i in maxi(1,floori(d/15.)):
   var lado=1. if (i+indice)%2==0 else -1.
   var off=(w*.5-.59)*lado
   var x=d*(float(i)+.36)/maxi(1,floori(d/15.))
   var p=a+u*x+n*off
   rejilla(p,u)
  # Roturas solo puntuales y separadas. Sobre el bordillo ya existente.
  if d>15. and int(bordillos_por_calle.get(nombre,0))<2:
   for f in [.21,.73,.49]:
    var lado=1. if indice%2==0 else -1.
    var p=a+u*(d*f)+n*(w*.5+(.08 if nombre in ASFALTO else -.24))*lado
    if libre(p,.50,2.0):
     bordillo(p,u,n*lado)
     bordillos_por_calle[nombre]=int(bordillos_por_calle.get(nombre,0))+1
     break
  # En las calles asfaltadas, no en plazas o mármol peatonal.
  if nombre in ASFALTO:
   if not cruces.has(nombre):
    for paso in nivel.aceras.cruces:
     if paso.nombre!=nombre:continue
     if Geometry2D.get_closest_point_to_segment(Vector2(paso.p.x,paso.p.z),line[1],line[2]).distance_to(Vector2(paso.p.x,paso.p.z))>.05:continue
     # El vado ya está validado con los obstáculos del mapa. Pintarlo
     # incluso si hay un sumidero cercano; no desalinear los rebajes.
     for j in range(-3,4):plano("detalle_pintura",paso.p+paso.n*float(j)*.63,paso.u,1.88,.37,Color("c4bdab"))
     sumar("pasos_peatonales",paso.p)
     cruces[nombre]=true
     break
   if d>14.:
    var lado=1. if indice%2==0 else -1.
    for f in [.26,.64]:
     marca(a+u*(d*f)+n*(w*.5-.92)*lado,u,n*lado)
  indice+=1
 print("PAVIMENTO · ",recuento)
 return recuento
