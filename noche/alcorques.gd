@tool
extends RefCounted

# Alcorques visuales: abiertos sobre el suelo existente, pavimento intacto
# y un pequeño reborde de piedra. Ni obstáculos físicos ni nodos por árbol.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const MATERIALES=["alcorque_tierra","alcorque_piedra","alcorque_hojas"]
var ciudad
var nivel
var posiciones:Array=[]
var recuento:Dictionary={}
var equipamiento:Array[Vector3]=[]

func preparar(c,l):
 ciudad=c;nivel=l
 posiciones.clear()
 equipamiento.clear()
 if is_instance_valid(l.patrol_car):
  for item in l.patrol_car.get_parent().get_children():
   if item is Node3D and (str(item.name).begins_with("Bolardo") or str(item.name).begins_with("Hidrante") or str(item.name).begins_with("Papelera")):
    equipamiento.append(item.global_position)
 recuento={"alcorques":0,"hojas":0,"jardineras":0,"sin_espacio":0}
 for i in MATERIALES.size():
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://noche/alcorques.gdshader")
  mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
  mat.set_shader_parameter("heat",ciudad.heat)
  mat.set_shader_parameter("noche_cine",1.)
  mat.set_shader_parameter("tipo",i)
  ciudad.material[MATERIALES[i]]=mat

func dentro(p:Vector3,centro:Vector3,u:Vector3,w:float,d:float)->bool:
 var off=p-centro
 return absf(off.dot(u))<w*.5+.24 and absf(off.dot(u.cross(UP)))<d*.5+.24

func jardinera(p:Vector3)->bool:
 # Parterres de la plaza de la Constitución y los jardines de San Miguel.
 var axis=Vector3(.8,0,-.6)
 for row in [[500,536,7,9],[511,545,9,7],[492,525,6,6],[516,517,7,10],[522,529,7,8],[511,505,6,7]]:
  var dir=axis if row[1]>490 else Vector3(.94,0,.342).normalized()
  if dentro(p,nivel.place(row),dir,row[2],row[3]):return true
 axis=Vector3(1,0,.12).normalized()
 for x in [-9.,2.,13.]:
  if dentro(p,Vector3(x,0,84.+x*.12),axis,8.,6.):return true
 return false

func eje_calle(p:Vector3)->Array:
 var q=Vector2(p.x,p.z);var best=INF
 var u=Vector3.RIGHT;var nombre=""
 for line in nivel.road:
  var dist=q.distance_to(Geometry2D.get_closest_point_to_segment(q,line[1],line[2]))
  if dist<best:
   best=dist
   u=nivel.v(line[1].direction_to(line[2]))
   nombre=line[0]
 return [best,u,nombre]

func espacio(p:Vector3,u:Vector3,r:float)->bool:
 var high=-INF;var low=INF
 var n=u.cross(UP)
 for i in [-1.,0.,1.]:
  for j in [-1.,0.,1.]:
   var q=p+(u*i+n*j)*r
   # El punto central coincide con el propio tronco; no se comprueba su caja.
   q.y=nivel.cota_objeto(q)
   if (i!=0. or j!=0.) and nivel.blocked(q,.095):return false
   if nivel.aceras.en_carril(Vector2(q.x,q.z)):return false
   low=minf(low,q.y);high=maxf(high,q.y)
 if high-low>.065:return false
 for prop in equipamiento:
  var offset=prop-p
  if absf(offset.dot(u))<r+.14 and absf(offset.dot(n))<r+.14:return false
 for fire in nivel.fires:
  if p.distance_to(fire[0])<r+1.6:return false
 for f in nivel.fountains:
  if p.distance_to(f)<r+1.8:return false
 for d in nivel.posiciones_pavimento:
  if p.distance_to(d.p)>=r*1.41+.36:continue
  # Una rejilla es un rectángulo estrecho y no una circunferencia.
  # Permite un alcorque próximo si existe separación real entre sus bordes.
  if d.tipo=="rejillas":
   var eje:Vector3=eje_calle(d.p)[1]
   var perpendicular=eje.cross(UP)
   var dif:Vector3=p-d.p
   var ancho_r=r*(absf(u.dot(eje))+absf(n.dot(eje)))
   var fondo_r=r*(absf(u.dot(perpendicular))+absf(n.dot(perpendicular)))
   if absf(dif.dot(eje))>ancho_r+.335+.04 or absf(dif.dot(perpendicular))>fondo_r+.17+.04:continue
  return false
 for row in posiciones:
  if p.distance_to(row.p)<(r+row.radio)*1.45:return false
 for cruce in nivel.aceras.cruces:
  if p.distance_to(cruce.p)<2.5:return false
 return true

func sobre(p:Vector3,h:float)->Vector3:
 return Vector3(p.x,nivel.cota_objeto(p)+h,p.z)

func cota_maxima(p:Vector3,u:Vector3,r:float)->float:
 var n=u.cross(UP);var y=-INF
 for i in range(-2,3):
  for j in range(-2,3):
   y=maxf(y,nivel.cota_objeto(p+(u*i+n*j)*r*.5))
 return y

func arriba(p:Vector3,y:float)->Vector3:
 return Vector3(p.x,y,p.z)

func marco(p:Vector3,u:Vector3,r:float,ancho:float,y:float):
 var h=.028 if r<=.36 else .055
 var n=u.cross(UP)
 var dirs=[-u-n,u-n,u+n,-u+n]
 var exterior=[];var interior=[];var suelo=[]
 for dir in dirs:
  exterior.append(arriba(p+dir*r,y+h))
  interior.append(arriba(p+dir*(r-ancho),y+h-.002))
  suelo.append(arriba(p+dir*(r-ancho),y+.014))
 # Tierra visible, no malla desplazada por debajo del pavimento previo.
 ciudad.quad("alcorque_tierra",suelo[0],suelo[1],suelo[2],suelo[3],FULL,Color("89725a"))
 for i in 4:
  var j=(i+1)%4
  var stone=Color("a19482").darkened(float(i%2)*.08)
  ciudad.quad("alcorque_piedra",exterior[i],exterior[j],interior[j],interior[i],FULL,stone)
  ciudad.quad("alcorque_piedra",sobre(exterior[i],.001),sobre(exterior[j],.001),exterior[j],exterior[i],FULL,stone.darkened(.17))
  ciudad.quad("alcorque_piedra",interior[i],interior[j],suelo[j],suelo[i],FULL,stone.darkened(.27))

func hojas(p:Vector3,u:Vector3,r:float,i:int,y:float):
 var n=u.cross(UP)
 var rng=RandomNumberGenerator.new()
 rng.seed=13681+i*127
 for j in rng.randi_range(5,9):
  var lado=1. if j%2==0 else -1.
  var q=p+u*rng.randf_range(-r*.64,r*.64)+n*lado*rng.randf_range(r*.31,r*.65)
  if p.distance_to(q)<.19:continue
  var eje=u.rotated(UP,rng.randf_range(0.,TAU))
  var s=rng.randf_range(.045,.078)
  var a=eje*s
  var b=eje.cross(UP)*s*.40
  var col=Color("8b633d").lerp(Color("b59a62"),rng.randf())
  ciudad.quad("alcorque_hojas",arriba(q-a,y+.017),arriba(q+b,y+.022),arriba(q+a,y+.017),arriba(q-b,y+.021),FULL,col)
  recuento.hojas+=1

func construir()->Dictionary:
 var arbolado=nivel.trees.duplicate()
 # Dos almeces editados directamente bajo la raíz del mapa, además de la
 # carpeta Arbolado. No se cambian sus posiciones ni colisiones.
 if is_instance_valid(nivel.patrol_car):
  for item in nivel.patrol_car.get_parent().get_children():
   if item is Sprite3D and item.scene_file_path.ends_with("/Almez.tscn"):
    arbolado.append([item.global_position,item.pixel_size*item.region_rect.size.y*item.scale.y])
 for i in arbolado.size():
  var row=arbolado[i]
  var p:Vector3=row[0]
  if jardinera(p):
   recuento.jardineras+=1
   continue
  var calle=eje_calle(p)
  # Los árboles en mitad del paseo peatonal conservan solamente un alcorque
  # rasante compacto. Las calzadas asfaltadas/vados se excluyen en espacio().
  var u:Vector3=calle[1]
  var r=.32 if calle[2] in ["OLLERÍAS","ARCO DE CORREOS"] and calle[0]<2.1 else clampf(float(row[1])*.075+.14,.45,.69)
  if not espacio(p,u,r):
   var cabe=false
   for compacto in [.42,.36,.32]:
    if compacto>=r:continue
    if espacio(p,u,compacto):
     r=compacto;cabe=true
     break
   if not cabe:
    recuento.sin_espacio+=1
    continue
  var y=cota_maxima(p,u,r)
  var borde=.065 if r<=.36 else .085
  marco(p,u,r,borde,y)
  hojas(p,u,r-borde,i,y)
  recuento.alcorques+=1
  posiciones.append({"p":p,"radio":r,"eje":u})
 print("ALCORQUES · ",recuento)
 return recuento
