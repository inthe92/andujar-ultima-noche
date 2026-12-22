@tool
extends RefCounted
# Papeles pequeños en la calle: un solo material, grupos de geometría,
# desplazamiento en GPU dentro de un espacio libre, nunca afectan al jugador.
var posiciones:Array[Vector3]=[]
const UP=Vector3.UP
func construir(ciudad,nivel)->int:
 posiciones.clear()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/ambiente/papeles_viento.gdshader")
 mat.set_shader_parameter("heat",ciudad.heat)
 mat.set_shader_parameter("noche_cine",1.)
 mat.set_shader_parameter("viento",1.)
 mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 ciudad.material["papeles_viento"]=mat
 var rng=RandomNumberGenerator.new()
 rng.seed=12222026
 var candidatos=[]
 for row in nivel.road:
  if row[0] not in ["OLLERÍAS","PLAZA DE LA CONSTITUCIÓN","PLAZA DE ESPAÑA","ARCO DE CORREOS"]:continue
  var a:Vector3=nivel.v(row[1]);var b:Vector3=nivel.v(row[2])
  var u=a.direction_to(b);var n=u.cross(UP)
  for i in range(3,maxi(3,floori(a.distance_to(b))-2),7):
   for lado in [-1.,1.]:candidatos.append(a+u*float(i)+n*lado*rng.randf_range(1.05,2.4))
 for i in range(candidatos.size()-1,0,-1):
  var j=rng.randi_range(0,i)
  var t=candidatos[i];candidatos[i]=candidatos[j];candidatos[j]=t
 for raw in candidatos:
  if posiciones.size()>=14:break
  var p:Vector3=raw
  p.y=nivel.cota_objeto(p)
  if not libre(p,nivel):continue
  if posiciones.any(func(q):return q.distance_to(p)<8.):continue
  var w=rng.randf_range(.19,.31);var d=rng.randf_range(.15,.26)
  var a=rng.randf_range(0.,TAU);var u=Vector3(cos(a),0,sin(a));var v=u.cross(UP)
  var col=Color(.62,.60,.52) if posiciones.size()%3 else Color(.43,.43,.38)
  var corners=[p-u*w*.54-v*d*.48,p+u*w*.48-v*d*.40,p+u*w*.51+v*d*.53,p-u*w*.40+v*d*.48]
  var st=ciudad.lote("papeles_viento",p)
  var middle=p+UP*.025
  var uv=[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
  for i in 4:
   for item in [[middle,Vector2(.5,.5)],[corners[i]+UP*.019,uv[i]],[corners[(i+1)%4]+UP*.019,uv[(i+1)%4]]]:
    st.set_uv(item[1]);st.set_uv2(Vector2(p.x,p.z));st.set_color(col);st.add_vertex(item[0])
  posiciones.append(p)
 print("PAPELES · ",posiciones.size())
 return posiciones.size()

func libre(p:Vector3,nivel)->bool:
 if nivel.blocked(p,.75):return false
 for x in [-.58,0.,.58]:
  for z in [-.58,0.,.58]:
   var q=p+Vector3(x,0,z)
   if nivel.aceras.en_carril(Vector2(q.x,q.z)) or absf(nivel.cota_objeto(q)-p.y)>.027:return false
 for fila in nivel.fires:
  if p.distance_to(fila[0])<2.8:return false
 for row in nivel.posiciones_alcorques:
  if p.distance_to(row.p)<row.radio*1.41+.75:return false
 for row in nivel.posiciones_senales:
  if p.distance_to(row.p)<.8:return false
 return true
