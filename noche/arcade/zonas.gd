extends RefCounted
# Fronteras transversales al recorrido de Ollerías hacia Plaza de España.
# Se calculan las secciones de calle dentro de los polígonos, sin cambiar el mapa.
const NOMBRES=["OLLERÍAS","JUEGO PELOTAS / OLLERÍAS","CONSTITUCIÓN / CALDEREROS","CORREOS / HOYO","AYUNTAMIENTO"]
const CORTES=[-58.,-19.,38.,78.]
# Cortes rectos perpendiculares a los ejes reales de Ollerías, Constitución,
# Valenciana y la Plaza de España. Las uniones del perfil discurren dentro
# de edificios, fuera de la superficie jugable; nunca hay un portón quebrado.
const PERFILES=[
 [Vector2(-64,-58),Vector2(8,-41.068),Vector2(32,-60.268),Vector2(104,-58)],
 [Vector2(-64,-19),Vector2(23,-35.2293),Vector2(52.36222,-4.99596),Vector2(77,-30.89721),Vector2(104,-19)],
 [Vector2(-64,38),Vector2(-38,5.885),Vector2(23,60.105),Vector2(32,30),Vector2(62,47.6),Vector2(104,38)],
 [Vector2(-64,64.60004),Vector2(104,90.446193846)]
]
const PRECIOS=[2500,6500,13000,20000]
const REQUISITOS=[3,7,12,16]
var zona:=0
var creditos:=0
var nivel
var vista:Node3D
var tramos:Array=[]
var aviso_final:=false

func preparar(l):
 nivel=l
 nivel.arcade_limite_z=INF
 nivel.arcade_limite_perfil.clear()
 for id in nivel.nodes.get_point_ids():nivel.nodes.set_point_disabled(id,false)

func final_abierto()->bool:return zona>=CORTES.size()
func requisito()->int:return 0 if final_abierto() else REQUISITOS[zona]
func precio()->int:return 0 if final_abierto() else PRECIOS[zona]
func siguiente()->String:return "SAN MIGUEL · OLA 20" if final_abierto() else NOMBRES[zona+1]

func aplicar(d):
 nivel.arcade_limite_z=INF if final_abierto() else CORTES[zona]
 nivel.arcade_limite_perfil=PackedVector2Array() if final_abierto() else PackedVector2Array(PERFILES[zona])
 for id in nivel.nodes.get_point_ids():
  var p=nivel.nodes.get_point_position(id)
  nivel.nodes.set_point_disabled(id,nivel.arcade_bloqueado(p,.64))
 d.refrescar_puntos(nivel)
 calcular_tramos()
 if is_instance_valid(vista):dibujar()
 print("ZONA ",zona+1," · ",NOMBRES[zona]," · puntos ",d.puntos.size()," · accesos ",tramos.size())

# Recorta cada recta sobre el perímetro real; la última décima se solapa
# con la pared para evitar huecos visibles por imprecisión del muestreo.
func calcular_tramos():
 tramos.clear()
 if final_abierto():return
 var perfil=PERFILES[zona]
 for i in range(perfil.size()-1):
  var a:Vector2=perfil[i];var b:Vector2=perfil[i+1]
  var largo=a.distance_to(b)
  var pasos=ceili(largo/.12)
  var inicio=-1.
  for j in range(pasos+1):
   var f=float(j)/pasos
   var dentro=nivel.inside(a.lerp(b,f))
   if dentro and inicio<0.:inicio=f
   elif not dentro and inicio>=0.:
    agregar_tramo(a,b,maxf(0.,inicio-.22/largo),minf(1.,f+.12/largo))
    inicio=-1.
  if inicio>=0.:agregar_tramo(a,b,maxf(0.,inicio-.22/largo),1.)

func agregar_tramo(a:Vector2,b:Vector2,desde:float,hasta:float):
 if (hasta-desde)*a.distance_to(b)<.20:return
 var p=a.lerp(b,desde);var q=a.lerp(b,hasta)
 tramos.append({"a":p,"b":q,"w":p.distance_to(q)})

func cerca(p:Vector3)->bool:
 if final_abierto():return false
 var pos=Vector2(p.x,p.z)
 for t in tramos:
  if Geometry2D.get_closest_point_to_segment(pos,t.a,t.b).distance_to(pos)<=3.5:return true
 return false

func comprar(d,p)->bool:
 if not cerca(p.p) or p.hp<=0:return false
 if d.superadas<requisito():
  d.anuncio="SUPERA LA OLEADA %d"%requisito();d.aviso=1.6
  return false
 if creditos<precio():
  d.anuncio="FALTAN %d CRÉDITOS"%(precio()-creditos);d.aviso=1.6
  return false
 creditos-=precio()
 zona+=1
 aplicar(d)
 d.anuncio="¡%s DESBLOQUEADO!"%NOMBRES[zona]
 if final_abierto():d.anuncio="¡AYUNTAMIENTO ABIERTO! · SAN MIGUEL EN OLA 20"
 d.aviso=3.
 return true

func montar(parent:Node3D):
 if parent.has_node("AccesosArcade"):parent.get_node("AccesosArcade").free()
 vista=Node3D.new();vista.name="AccesosArcade";parent.add_child(vista)
 dibujar()

func caja(parent:Node3D,at:Vector3,size_:Vector3,mat:Material):
 var box=BoxMesh.new();box.size=size_
 var obj=MeshInstance3D.new();obj.mesh=box;obj.material_override=mat
 parent.add_child(obj);obj.position=at

func dibujar():
 for child in vista.get_children():child.free()
 if final_abierto():return
 var oscuro=StandardMaterial3D.new();oscuro.albedo_color=Color("#292c32");oscuro.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var amarillo=StandardMaterial3D.new();amarillo.albedo_color=Color("#c79b33");amarillo.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var nervio=StandardMaterial3D.new();nervio.albedo_color=Color("#3d4249");nervio.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for t in tramos:
  var w:float=t.w
  var mid:Vector2=(t.a+t.b)*.5
  var dir:Vector2=(t.b-t.a).normalized()
  # Todas las piezas están en el espacio local de la recta transversal.
  # El cierre coincide con el perfil físico incluso sobre coches y azoteas.
  var porton=Node3D.new()
  porton.name="PortonRecto"
  vista.add_child(porton,true)
  porton.position=Vector3(mid.x,0,mid.y)
  porton.rotation.y=-atan2(dir.y,dir.x)
  caja(porton,Vector3(0,2.1,0),Vector3(w,4.2,.22),oscuro)
  for y in [.24,1.05,3.85]:caja(porton,Vector3(0,y,-.13),Vector3(w,.15,.07),amarillo)
  for y in [1.32,1.63,1.94,2.25,2.56,2.87,3.18,3.49]:caja(porton,Vector3(0,y,-.12),Vector3(w,.045,.045),nervio)
  for x in range(maxi(1,ceili(w/2.5))):
   var at=-w*.5+(x+.5)*w/maxi(1,ceili(w/2.5))
   caja(porton,Vector3(at,2.1,-.15),Vector3(.14,4.2,.12),nervio)
  var rotulo=Label3D.new();rotulo.text="ACCESO CERRADO\n%d CR · E / Y"%precio()
  rotulo.font_size=42;rotulo.pixel_size=minf(.006,maxf(.003,w/1600.));rotulo.modulate=Color("#fff2db")
  rotulo.outline_size=9;rotulo.double_sided=false
  porton.add_child(rotulo);rotulo.position=Vector3(0,2.45,-.26);rotulo.rotation.y=PI
