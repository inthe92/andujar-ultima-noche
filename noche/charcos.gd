@tool
extends RefCounted

# Máscara de agua asentada en el pavimento del Centro, sin duplicar la malla.
# 8 texels/m conservan un contorno orgánico dentro de una estética retro.
const ORIGEN=Vector2(-64,-101)
const TAM=Vector2(168,225)
const PIX=8.
const UP=Vector3.UP
const CALLES=["OLLERÍAS","HOYO","VALENCIANA","TRUCO","ARCO DE CORREOS","PLAZA DE LA CONSTITUCIÓN","PLAZA DE ESPAÑA"]
var ciudad
var nivel
var mascara:Image
var textura:ImageTexture
var posiciones:Array=[]
var recuento:Dictionary={}

func preparar(c,l):
 ciudad=c;nivel=l;posiciones.clear()
 recuento={"charcos":0,"calzada":0,"peatonales":0,"metros_aprox":0.}
 mascara=Image.create(int(TAM.x*PIX),int(TAM.y*PIX),false,Image.FORMAT_R8)
 mascara.fill(Color.BLACK)

func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)

func libre(p:Vector3,u:Vector3,a:float,b:float,nombre:String)->bool:
 var n=u.cross(UP)
 var y0=nivel.cota_objeto(p);var h_max=-INF;var h_min=INF
 var asfaltada=nombre in nivel.aceras.ASFALTO
 for i in [-1.,-.5,0.,.5,1.]:
  for j in [-1.,-.5,0.,.5,1.]:
   if i*i+j*j>1.3:continue
   var q:Vector3=p+u*(a*i*1.14)+n*(b*j*1.14)
   q.y=nivel.cota_objeto(q)
   if nivel.blocked(q,.13):return false
   if asfaltada:
    if not nivel.aceras.en_carril(xy(q)) or absf(q.y-(nivel.aceras.CALZADA+.001))>.009:return false
   else:
    # No mojar jardines, bordillos, pasos elevados ni otros niveles.
    if nivel.aceras.en_carril(xy(q)) or q.y>.023:return false
   h_max=maxf(h_max,q.y);h_min=minf(h_min,q.y)
 if h_max-h_min>.022:return false
 for fire in nivel.fires:
  if p.distance_to(fire[0])<maxf(a,b)+1.4:return false
 for fuente in nivel.fountains:
  if p.distance_to(fuente)<maxf(a,b)+1.7:return false
 for d in nivel.posiciones_pavimento:
  var residual=d.p-p
  if absf(residual.dot(u))<a*1.16+.42 and absf(residual.dot(n))<b*1.16+.42:return false
 for d in nivel.posiciones_alcorques:
  if p.distance_to(d.p)<maxf(a,b)+d.radio*1.41:return false
 for d in nivel.posiciones_senales:
  if p.distance_to(d.p)<maxf(a,b)+.25:return false
 for cruce in nivel.aceras.cruces:
  var delta=p-cruce.p
  if absf(delta.dot(cruce.u))<a*1.2+1.9 and absf(delta.dot(cruce.n))<b*1.2+4.:return false
 for row in posiciones:
  if p.distance_to(row.p)<maxf(a,b)+row.a+2.:return false
 # Respetar los límites del mapa de máscara.
 return Rect2(ORIGEN,TAM).grow(-maxf(a,b)*1.3).has_point(xy(p)) and absf(y0-h_min)<.022

func pintar(p:Vector3,u:Vector3,a:float,b:float,fase:float,nombre:String):
 var n=u.cross(UP)
 var centre=xy(p)
 var dx=absf(u.x)*a+absf(n.x)*b
 var dy=absf(u.z)*a+absf(n.z)*b
 var start=((centre-Vector2(dx,dy)*1.25-ORIGEN)*PIX).floor()
 var end=((centre+Vector2(dx,dy)*1.25-ORIGEN)*PIX).ceil()
 for z in range(maxi(0,int(start.y)),mini(mascara.get_height(),int(end.y)+1)):
  for x in range(maxi(0,int(start.x)),mini(mascara.get_width(),int(end.x)+1)):
   var at=Vector2(float(x)+.5,float(z)+.5)/PIX+ORIGEN
   var off=at-centre
   var q=Vector2(off.dot(xy(u))/a,off.dot(xy(n))/b)
   var ang=q.angle()
   # Dos ondas irregulares hacen lóbulos naturales y pequeños entrantes.
   var borde=1.+.11*sin(3.*ang+fase)+.066*cos(7.*ang+fase*1.7)+.031*sin(11.*ang-fase)
   var f=1.-smoothstep(borde-.25,borde,q.length())
   if f<=0.:continue
   # Recorte final por texel, incluso si el contorno irregular sale del
   # elipsoide comprobado. No cubrir acera, vado o parterre.
   var y=nivel.cota_objeto(nivel.v(at))
   if nombre in nivel.aceras.ASFALTO:
    if not nivel.aceras.en_carril(at) or absf(y-(nivel.aceras.CALZADA+.001))>.009:continue
   elif nivel.aceras.en_carril(at) or y>.023:continue
   mascara.set_pixel(x,z,Color(maxf(mascara.get_pixel(x,z).r,f),0,0))

func proponer(p:Vector3,u:Vector3,a:float,b:float,nombre:String,fase:float)->bool:
 if not libre(p,u,a,b,nombre):return false
 pintar(p,u,a,b,fase,nombre)
 posiciones.append({"p":p,"a":a,"b":b,"eje":u,"calle":nombre})
 recuento.charcos+=1
 if nombre in nivel.aceras.ASFALTO:recuento.calzada+=1
 else:recuento.peatonales+=1
 recuento.metros_aprox+=PI*a*b
 return true

func cerca_lampara(p:Vector3)->float:
 var d=INF
 for l in nivel.lamps:d=minf(d,p.distance_to(l))
 return d

func construir()->Dictionary:
 var rng=RandomNumberGenerator.new()
 rng.seed=82019
 for line in nivel.road:
  if line[0] not in CALLES:continue
  var nombre:String=line[0]
  var a:Vector3=nivel.v(line[1]);var b:Vector3=nivel.v(line[2])
  var u=a.direction_to(b);var n=u.cross(UP);var d=a.distance_to(b)
  if d<12.:continue
  var cantidad=maxi(1,floori(d/(15. if nombre in nivel.aceras.ASFALTO else 18.)))
  for k in cantidad:
   var along=d*(float(k)+.5)/cantidad
   var largo=rng.randf_range(.85,1.65)
   var ancho=rng.randf_range(.43,.88)
   var fase=rng.randf_range(0.,TAU)
   var opciones=[]
   for adv in [0.,1.7,-1.7,3.8,-3.8,5.1,-5.1]:
    if along+adv<2.1 or along+adv>d-2.1:continue
    for lado in [-1.,1.]:
     for off in [.65,1.20,1.55]:
      var p=a+u*(along+adv)+n*off*lado
      opciones.append({"p":p,"luz":cerca_lampara(p)})
   opciones.sort_custom(func(x,y):return x.luz<y.luz)
   for opt in opciones:
    if proponer(opt.p,u,largo,ancho,nombre,fase):break
 textura=ImageTexture.create_from_image(mascara)
 for tex in ["asfalto","marmol","adoquin","baldosa","granito"]:
  if not ciudad.material.has(tex):continue
  var mat=ciudad.material[tex]
  mat.set_shader_parameter("mascara_charcos",textura)
  mat.set_shader_parameter("origen_charcos",ORIGEN)
  mat.set_shader_parameter("tam_charcos",TAM)
  mat.set_shader_parameter("charcos_activos",true)
 recuento.metros_aprox=roundf(recuento.metros_aprox*10.)/10.
 print("CHARCOS · ",recuento)
 return recuento
