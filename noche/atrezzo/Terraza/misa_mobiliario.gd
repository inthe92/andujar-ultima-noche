@tool
extends Node3D
@export_enum("Mesa","Silla","Sombrilla") var tipo:int=0
var st:SurfaceTool
const UP=Vector3.UP
func _ready():
 if has_node("Modelo"):return
 construir()
func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
 for v in [a,b,c]:
  st.set_color(col)
  st.add_vertex(v)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 tri(a,b,c,col);tri(a,c,d,col)
func caja(p:Vector3,size:Vector3,col:Color):
 var x=Vector3(size.x*.5,0,0)
 var z=Vector3(0,0,size.z*.5)
 var y=UP*size.y*.5
 var a=p-x-z-y
 var b=p+x-z-y
 var c=p+x+z-y
 var d=p-x+z-y
 var H=y*2.
 quad(a,b,b+H,a+H,col)
 quad(b,c,c+H,b+H,col)
 quad(c,d,d+H,c+H,col)
 quad(d,a,a+H,d+H,col)
 quad(a+H,b+H,c+H,d+H,col)
 quad(d,c,b,a,col)
func cilindro(p:Vector3,r0:float,r1:float,h:float,col:Color,seg:int=10):
 for j in seg:
  var a=TAU*float(j)/seg
  var b=TAU*float(j+1)/seg
  var d0=Vector3(cos(a),0,sin(a))
  var d1=Vector3(cos(b),0,sin(b))
  quad(p+d0*r0,p+d1*r0,p+d1*r1+UP*h,p+d0*r1+UP*h,col)
  tri(p+UP*h,p+d1*r1+UP*h,p+d0*r1+UP*h,col.lightened(.025))
  tri(p,p+d0*r0,p+d1*r0,col)
# Perfil redondeado y bisel de baja densidad, para el tablero y las
# carcasas moldeadas de las sillas. Todo se integra en una sola malla.
func contorno(ancho:float,alto:float,radio:float)->Array[Vector2]:
 var pts:Array[Vector2]=[]
 for k in 4:
  var centro=Vector2((ancho*.5-radio)*(1. if k==0 or k==3 else -1.),(alto*.5-radio)*(1. if k<2 else -1.))
  for j in 4:
   var a=k*PI*.5+float(j)*PI/6.
   pts.append(centro+Vector2(cos(a),sin(a))*radio)
 return pts
func panel(p:Vector3,u:Vector3,v:Vector3,n:Vector3,w:float,h:float,radio:float,grosor:float,col:Color,curva:float=0.):
 var pts=contorno(w,h,radio)
 var anillos:Array=[]
 for row in [[-.5,.94],[-.28,1.],[.28,1.],[.5,.94]]:
  var ring:Array[Vector3]=[]
  for q in pts:
   var q2=q*float(row[1])
   # Respaldo ligeramente envolvente, asiento cóncavo en el centro.
   var elevacion=curva*pow(abs(q2.x)/(w*.5),2.)
   ring.append(p+u*q2.x+v*q2.y+n*(float(row[0])*grosor+elevacion))
  anillos.append(ring)
 for k in range(3):
  for j in pts.size():
   var j2=(j+1)%pts.size()
   var tint=col.lightened(.055) if k==2 else col.darkened(.13)
   quad(anillos[k][j],anillos[k][j2],anillos[k+1][j2],anillos[k+1][j],tint)
 for j in pts.size():
  var j2=(j+1)%pts.size()
  tri(p-n*grosor*.5,anillos[0][j2],anillos[0][j],col.darkened(.08))
  tri(p+n*grosor*.5,anillos[3][j],anillos[3][j2],col)
func tubo(perfil:Array,radios:Array,col:Color,seg:int=8):
 # Aro ortogonal a la dirección local en cada extremo y curva.
 var rings:Array=[]
 for i in perfil.size():
  var p:Vector3=perfil[i]
  var dir:Vector3=(perfil[mini(i+1,perfil.size()-1)]-perfil[maxi(i-1,0)]).normalized()
  var x=dir.cross(Vector3.RIGHT).normalized()
  if x.length_squared()<.01:x=dir.cross(Vector3.FORWARD).normalized()
  var z=dir.cross(x).normalized()
  var ring:Array[Vector3]=[]
  for j in seg:
   var a=TAU*float(j)/seg
   ring.append(p+(x*cos(a)+z*sin(a))*float(radios[i]))
  rings.append(ring)
 for i in range(rings.size()-1):
  for j in seg:
   var k=(j+1)%seg
   quad(rings[i][j],rings[i][k],rings[i+1][k],rings[i+1][j],col)
 for j in seg:
  var k=(j+1)%seg
  tri(perfil[0],rings[0][k],rings[0][j],col)
  tri(perfil[-1],rings[-1][j],rings[-1][k],col)
func mesa_referencia():
 var metal=Color("34383a")
 var sobre=Color("37383b")
 # Tablero negro cuadrado con canto fino y esquinas ligeramente redondeadas.
 panel(Vector3(0,.733,0),Vector3.RIGHT,Vector3.BACK,UP,.79,.79,.025,.044,sobre)
 panel(Vector3(0,.700,0),Vector3.RIGHT,Vector3.BACK,UP,.70,.70,.03,.025,metal.darkened(.16))
 # Cuatro patas tubulares: codo hacia el interior bajo el tablero.
 for x in [-1.,1.]:
  for z in [-1.,1.]:
   var puntos=[Vector3(x*.315,.020,z*.315),Vector3(x*.305,.12,z*.305),Vector3(x*.292,.57,z*.292),Vector3(x*.287,.645,z*.287),Vector3(x*.274,.681,z*.274),Vector3(x*.237,.697,z*.237)]
   tubo(puntos,[.020,.020,.023,.023,.023,.022],metal)
   cilindro(Vector3(x*.315,0.,z*.315),.022,.021,.022,metal.darkened(.37),8)
func silla_referencia():
 var metal=Color("343a3d")
 var plast=Color("3c4246")
 # Una concha de asiento suave; el hueco lumbar sigue abierto.
 panel(Vector3(0,.457,.012),Vector3.RIGHT,Vector3.BACK,UP,.455,.423,.058,.042,plast,.017)
 # Respaldo sólido curvo, sin barrotes. Inclinado hacia atrás.
 var v=Vector3(0,1,-.22).normalized()
 var n=Vector3(0,.22,1).normalized()
 panel(Vector3(0,.733,-.192),Vector3.RIGHT,v,n,.444,.300,.070,.035,plast,.020)
 for k in [-1.,1.]:
  var x=float(k)
  # Patas y soporte trasero continuos, con abertura debajo del respaldo.
  tubo([Vector3(x*.231,.014,-.245),Vector3(x*.217,.12,-.224),Vector3(x*.196,.41,-.169),Vector3(x*.195,.49,-.185),Vector3(x*.219,.665,-.209),Vector3(x*.214,.826,-.225)], [.015,.017,.024,.024,.021,.019],metal)
  tubo([Vector3(x*.229,.014,.219),Vector3(x*.220,.12,.207),Vector3(x*.208,.37,.176),Vector3(x*.214,.461,.169),Vector3(x*.243,.541,.145),Vector3(x*.25,.590,.112),Vector3(x*.252,.607,.071),Vector3(x*.250,.607,-.108),Vector3(x*.229,.613,-.184),Vector3(x*.205,.638,-.215)], [.015,.017,.020,.022,.023,.025,.026,.026,.025,.023],metal.lightened(.03))
  cilindro(Vector3(x*.231,0.,-.245),.017,.017,.019,metal.darkened(.30),8)
  cilindro(Vector3(x*.229,0.,.219),.017,.017,.019,metal.darkened(.30),8)
 # Travesaños bajo la carcasa, visibles al observar desde atrás.
 tubo([Vector3(-.194,.421,.12),Vector3(.194,.421,.12)],[.018,.018],metal)
 tubo([Vector3(-.19,.419,-.13),Vector3(.19,.419,-.13)],[.018,.018],metal)
func construir():
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var metal=Color("343437")
 var plast=Color("444548")
 if tipo==0:
  mesa_referencia()
 elif tipo==1:
  silla_referencia()
 else:
  var tela=Color("9d8b72")
  cilindro(Vector3.ZERO,.20,.20,.12,metal,10)
  cilindro(Vector3(0,.1,0),.044,.044,2.91,metal,10)
  # Sombrilla de terraza de 4,65 m: cuatro mesas por cubierta.
  var cima=Vector3(0,3.05,0)
  var esquinas=[Vector3(-2.325,2.38,-2.325),Vector3(2.325,2.38,-2.325),Vector3(2.325,2.38,2.325),Vector3(-2.325,2.38,2.325)]
  for i in 4:
   var a:Vector3=esquinas[i]
   var b:Vector3=esquinas[(i+1)%4]
   for j in 4:
    var e0=a.lerp(b,float(j)/4.)
    var e1=a.lerp(b,float(j+1)/4.)
    var m0=cima.lerp(e0,.54)+UP*.075
    var m1=cima.lerp(e1,.54)+UP*.075
    var color=tela*(Color(.96,.96,.96) if i%2 else Color.WHITE)
    tri(cima,m0,m1,color)
    quad(m0,e0,e1,m1,color)
    var m=(e0+e1)*.5
    quad(e0,m,m-UP*.15,e0-UP*.105,color.darkened(.07))
    quad(m,e1,e1-UP*.105,m-UP*.15,color.darkened(.07))
   tubo([Vector3(0,2.97,0),a-UP*.025],[.019,.015],metal)
  cilindro(Vector3(0,3.04,0),.055,.035,.065,metal,8)
 var mesh=MeshInstance3D.new()
 mesh.name="Modelo"
 mesh.mesh=st.commit()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/atrezzo/Terraza/misa_mobiliario.gdshader")
 mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 mat.set_shader_parameter("noche_cine",1.)
 mat.set_shader_parameter("tipo_mueble",tipo)
 mat.set_shader_parameter("logo_mesa",load("res://noche/atrezzo/Terraza/LogoMesaMisa.png"))
 mesh.material_override=mat
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mesh.visibility_range_end=55.
 add_child(mesh)
 # Obstáculos nativos: solo la base de las sombrillas, no el tejido alto.
 var body=StaticBody3D.new()
 body.name="Barrera"
 add_child(body)
 var shape=CollisionShape3D.new()
 shape.name="Limite"
 var b=BoxShape3D.new()
 b.size=Vector3(.79,.755,.79) if tipo==0 else (Vector3(.53,.89,.49) if tipo==1 else Vector3(.37,2.38,.37))
 shape.shape=b
 shape.position.y=b.size.y*.5
 shape.add_to_group("obstaculo_centro")
 body.add_child(shape)
