@tool
extends RefCounted

# Señalización urbana ficticia inspirada en España; no reproduce un
# inventario oficial. Geometría agrupada por material y sector, sin colisión.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const TIPOS=["stop","ceda","paso","peatonal","restriccion"]
const SVG_INICIO='<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'
const SVG_FIN='</svg>'
const PEATON='<circle cx="64" cy="33" r="9"/><path d="M56 48 L68 48 73 70 86 100 74 105 60 81 50 105 40 104 48 72 49 58 34 71 29 62 47 45 Z M68 49 83 63 96 62 97 71 79 74 66 64 Z"/>'
var ciudad
var nivel
var posiciones:Array=[]
var toldos:Array=[]
var recuento:Dictionary={}

func grafica(tipo:String)->String:
 match tipo:
  "stop":
   return '<path fill="#651f1e" d="M37 0H91L128 37V91L91 128H37L0 91V37Z"/><path fill="#d2c7af" d="M39 4H89L124 39V89L89 124H39L4 89V39Z"/><path fill="#9d2629" d="M41 8H87L120 41V87L87 120H41L8 87V41Z"/><path fill="none" stroke="#ded5be" stroke-width="7" stroke-linecap="square" stroke-linejoin="round" d="M33 48H17V63H33V80H17 M42 48H61 M52 48V80 M70 48H85V80H70Z M95 80V48H111V64H95"/>'
  "ceda":
   return '<path fill="#8f2424" d="M0 0H128L64 128Z"/><path fill="#d9d4c4" d="M17 11H111L64 104Z"/>'
  "paso":
   return '<path fill="#345879" d="M0 0H128V128H0Z"/><path fill="#d7d4be" d="M64 9L118 108H10Z"/><g fill="#283037" transform="translate(24 9) scale(.63)">'+PEATON+'</g><path stroke="#283037" stroke-width="5" d="M30 91H45M54 91H70M79 91H94"/>'
  "peatonal":
   return '<circle fill="#385e85" cx="64" cy="64" r="64"/><circle fill="none" stroke="#c7c7b9" stroke-width="2" cx="64" cy="64" r="59"/><g fill="#e1ddc8">'+PEATON+'</g>'
  _:
   return '<circle fill="#a82d2c" cx="64" cy="64" r="64"/><circle fill="#d5d0ba" cx="64" cy="64" r="46"/><circle fill="none" stroke="#e1d9bf" stroke-width="2" cx="64" cy="64" r="61"/>'

func preparar(c,l,huellas:Array=[]):
 ciudad=c;nivel=l;posiciones.clear();toldos=huellas
 recuento={"stop":0,"ceda":0,"paso":0,"peatonal":0,"restriccion":0,"total":0}
 for tipo in TIPOS+["metal"]:
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://noche/senales_trafico.gdshader")
  mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
  mat.set_shader_parameter("heat",ciudad.heat)
  mat.set_shader_parameter("noche_cine",1.)
  mat.set_shader_parameter("es_placa",tipo!="metal")
  if tipo!="metal":
   var im=Image.new()
   im.load_svg_from_string(SVG_INICIO+grafica(tipo)+SVG_FIN)
   mat.set_shader_parameter("placa",ImageTexture.create_from_image(im))
  ciudad.material["trafico_"+tipo]=mat

func poligono(tipo:String)->Array:
 match tipo:
  "stop":return [Vector2(.289,0),Vector2(.711,0),Vector2(1,.289),Vector2(1,.711),Vector2(.711,1),Vector2(.289,1),Vector2(0,.711),Vector2(0,.289)]
  "ceda":return [Vector2(0,0),Vector2(1,0),Vector2(.5,1)]
  "paso":return [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
 var out=[]
 for i in 16:
  var a=TAU*float(i)/16.
  out.append(Vector2(.5,.5)+Vector2(cos(a),sin(a))*.5)
 return out

func triangulo(tex:String,p0:Vector3,p1:Vector3,p2:Vector3,uv0:Vector2,uv1:Vector2,uv2:Vector2,col:Color):
 var st=ciudad.lote(tex,(p0+p1+p2)/3.)
 for row in [[p0,uv0],[p1,uv1],[p2,uv2]]:
  st.set_color(col);st.set_uv(row[1]);st.add_vertex(row[0])

func cilindro(p:Vector3,r:float,h:float,col:Color):
 for i in 6:
  var a=TAU*i/6.;var b=TAU*(i+1)/6.
  var pa=p+Vector3(cos(a)*r,0,sin(a)*r)
  var pb=p+Vector3(cos(b)*r,0,sin(b)*r)
  ciudad.quad("trafico_metal",pa,pb,pb+UP*h,pa+UP*h,FULL,col.lightened(float(i%3)*.035))

func placa(p:Vector3,normal:Vector3,tipo:String,w:float,h:float):
 var poly=poligono(tipo)
 var r=UP.cross(normal)
 var front=[];var back=[]
 for uv in poly:
  var q=p+r*(uv.x-.5)*w+UP*(.5-uv.y)*h
  front.append(q+normal*.013)
  back.append(q-normal*.013)
 for i in poly.size():
  var j=(i+1)%poly.size()
  triangulo("trafico_"+tipo,p+normal*.013,front[i],front[j],Vector2(.5,.5),poly[i],poly[j],Color.WHITE)
  triangulo("trafico_metal",p-normal*.013,back[j],back[i],Vector2(.5,.5),poly[j],poly[i],Color("777b79"))
  ciudad.quad("trafico_metal",front[i],front[j],back[j],back[i],FULL,Color("858b87"))
 # Dos pequeñas bridas metálicas en la cara posterior.
 for y in [-.16,.16]:
  var q=p+UP*y-normal*.026
  ciudad.quad("trafico_metal",q-r*.055-UP*.017,q+r*.055-UP*.017,q+r*.055+UP*.017,q-r*.055+UP*.017,FULL,Color("929590"))

func libre(p:Vector3,normal:Vector3)->bool:
 p.y=nivel.cota_objeto(p)
 var r=UP.cross(normal)
 for u in [-.30,0.,.30]:
  var q=p+r*u
  if nivel.aceras.en_carril(Vector2(q.x,q.z)):return false
  if nivel.blocked(q,.13) or nivel.blocked(q+UP*2.15,.22):return false
 if nivel.blocked(p,.23):return false
 # Las lonas sobresalen hasta 1.82 m: el poste debe quedar fuera de su volumen.
 for toldo in toldos:
  var v=p-toldo.a
  var x=v.dot(toldo.u);var z=v.dot(toldo.n)
  if x < -.38 or x > toldo.a.distance_to(toldo.b)+.38 or z < -.38 or z > toldo.profundidad+.38:continue
  if toldo.bajo<p.y+2.48 and toldo.alto>p.y+1.79:return false
 for row in nivel.trees:
  if p.distance_to(row[0])<.8:return false
 for lam in nivel.lamps:
  if p.distance_to(lam)<.7:return false
 for fire in nivel.fires:
  if p.distance_to(fire[0])<2.65:return false
 for f in nivel.fountains:
  if p.distance_to(f)<1.9:return false
 for row in nivel.posiciones_alcorques:
  if p.distance_to(row.p)<row.radio*1.41+.22:return false
 for row in nivel.posiciones_pavimento:
  if p.distance_to(row.p)<.55:return false
 for row in posiciones:
  if p.distance_to(row.p)<3.1:return false
 for row in nivel.aceras.cruces:
  var off=p-row.p
  if absf(off.dot(row.u))<1.88 and absf(off.dot(row.n))<4.2:return false
 return true

func poner(p:Vector3,normal:Vector3,tipo:String,nombre:String)->bool:
 normal=normal.normalized()
 if not libre(p,normal):return false
 p.y=nivel.cota_objeto(p)
 if nombre in nivel.aceras.ASFALTO and p.y<.10:return false
 cilindro(p,.027,2.38,Color("898c83"))
 cilindro(p,.056,.076,Color("737875"))
 placa(p+UP*2.13+normal*.057,normal,tipo,.66,.58 if tipo=="ceda" else .66)
 recuento[tipo]+=1;recuento.total+=1
 posiciones.append({"tipo":tipo,"p":p,"normal":normal,"calle":nombre})
 return true

func buscar(a:Vector3,u:Vector3,ancho:float,tipo:String,nombre:String,sentido:float=1.)->bool:
 var n=u.cross(UP)
 # Poste cerca del borde, deja libres la calzada y las rampas.
 for avance in [0.,1.4,-1.4,2.6,-2.6,4.0,-4.0,5.6,-5.6,7.2,-7.2]:
  for off in [ancho+.33,ancho+.45,ancho+.76,ancho+1.05]:
   for lado in [sentido,-sentido]:
    var p=a+u*avance+n*off*lado
    if poner(p,-u*sentido,tipo,nombre):return true
 return false

func construir()->Dictionary:
 # Cruces existentes: avisos a ambos sentidos a distancia suficiente del vado.
 for cruce in nivel.aceras.cruces:
  for lado in [-1.,1.]:
   buscar(cruce.p-cruce.u*3.35*lado,cruce.u,2.35,"paso",cruce.nombre,lado)
 # Entradas/salidas del trazado asfaltado: una señal por calle.
 var vistas={}
 for tramo in nivel.aceras.tramos:
  if vistas.has(tramo.nombre):continue
  var u:Vector3=nivel.v(tramo.u)
  var a:Vector3=nivel.v(tramo.a)
  var b=a+u*tramo.d
  var tipo="stop" if tramo.nombre=="HOYO" else "ceda"
  if buscar(b-u*3.0,u,2.35,tipo,tramo.nombre) or buscar(a+u*3.0,u,2.35,tipo,tramo.nombre,-1.):
   vistas[tramo.nombre]=true
 # Accesos peatonales e itinerarios a plazas (restringen tráfico rodado).
 var calles={}
 for line in nivel.road:
  if line[0] not in ["OLLERÍAS","ARCO DE CORREOS","PLAZA DE LA CONSTITUCIÓN","PLAZA DE ESPAÑA"]:continue
  if not calles.has(line[0]):calles[line[0]]=[]
  calles[line[0]].append(line)
 for nombre in calles:
  var lines=calles[nombre]
  var first=lines.front();var last=lines.back()
  var a:Vector3=nivel.v(first[1]);var b:Vector3=nivel.v(first[2])
  var last_a:Vector3=nivel.v(last[1]);var last_b:Vector3=nivel.v(last[2])
  var u=a.direction_to(b);var v=last_a.direction_to(last_b)
  var w=3.0 if nombre=="OLLERÍAS" else 2.4
  buscar(a+u*4.,u,w,"peatonal",nombre)
  buscar(last_b-v*4.,v,w,"restriccion",nombre,-1.)
 print("SEÑALES · ",recuento)
 return recuento
