extends RefCounted
# Fronteras transversales al recorrido de Ollerías hacia Plaza de España.
# Se calculan las secciones de calle dentro de los polígonos, sin cambiar el mapa.
const NOMBRES=["OLLERÍAS","JUEGO PELOTAS / OLLERÍAS","CONSTITUCIÓN / CALDEREROS","CORREOS / HOYO","AYUNTAMIENTO"]
const CORTES=[-58.,-19.,38.,78.]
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
 for id in nivel.nodes.get_point_ids():nivel.nodes.set_point_disabled(id,false)

func final_abierto()->bool:return zona>=CORTES.size()
func requisito()->int:return 0 if final_abierto() else REQUISITOS[zona]
func precio()->int:return 0 if final_abierto() else PRECIOS[zona]
func siguiente()->String:return "AYUNTAMIENTO · OLA 20" if final_abierto() else NOMBRES[zona+1]

func aplicar(d):
 nivel.arcade_limite_z=INF if final_abierto() else CORTES[zona]
 for id in nivel.nodes.get_point_ids():
  var p=nivel.nodes.get_point_position(id)
  nivel.nodes.set_point_disabled(id,p.z+.64>nivel.arcade_limite_z)
 d.refrescar_puntos(nivel)
 calcular_tramos()
 if is_instance_valid(vista):dibujar()
 print("ZONA ",zona+1," · ",NOMBRES[zona]," · puntos ",d.puntos.size()," · accesos ",tramos.size())

func calcular_tramos():
 tramos.clear()
 if final_abierto():return
 var z:float=CORTES[zona]
 var inicio=INF
 for i in range(-256,421):
  var x=float(i)*.25
  var dentro=nivel.inside(Vector2(x,z))
  if dentro and inicio==INF:inicio=x
  elif not dentro and inicio!=INF:
   if x-inicio>.75:tramos.append(Vector2(inicio-.15,x+.15))
   inicio=INF
 if inicio!=INF:tramos.append(Vector2(inicio,105.))

func cerca(p:Vector3)->bool:
 if final_abierto() or absf(p.z-CORTES[zona])>3.5:return false
 for t in tramos:
  if p.x>=t.x-.7 and p.x<=t.y+.7:return true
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
 if final_abierto():d.anuncio="¡AYUNTAMIENTO ABIERTO! SUPERA LA OLA 20"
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
 var z:float=CORTES[zona]
 var oscuro=StandardMaterial3D.new();oscuro.albedo_color=Color("#292c32");oscuro.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var amarillo=StandardMaterial3D.new();amarillo.albedo_color=Color("#c79b33");amarillo.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for t in tramos:
  var w:float=t.y-t.x
  var mid:float=(t.x+t.y)*.5
  # Una barrera de cierre modular muy barata. La frontera de la simulación
  # no depende de la altura: tampoco puede saltarse usando un impulso.
  caja(vista,Vector3(mid,2.1,z),Vector3(w,4.2,.22),oscuro)
  var nervio=StandardMaterial3D.new();nervio.albedo_color=Color("#3d4249");nervio.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  for y in [.24,1.05,3.85]:caja(vista,Vector3(mid,y,z-.13),Vector3(w,.15,.07),amarillo)
  for y in [1.32,1.63,1.94,2.25,2.56,2.87,3.18,3.49]:caja(vista,Vector3(mid,y,z-.12),Vector3(w,.045,.045),nervio)
  for x in range(maxi(1,ceili(w/2.5))):
   var at=t.x+(x+.5)*w/maxi(1,ceili(w/2.5))
   caja(vista,Vector3(at,2.1,z-.15),Vector3(.14,4.2,.12),nervio)
  var rotulo=Label3D.new();rotulo.text="ACCESO CERRADO\n%d CR · E / Y"%precio()
  rotulo.font_size=42;rotulo.pixel_size=minf(.006,maxf(.003,w/1600.));rotulo.modulate=Color("#fff2db")
  rotulo.outline_size=9;rotulo.double_sided=false
  vista.add_child(rotulo);rotulo.position=Vector3(mid,2.45,z-.26);rotulo.rotation.y=PI
