extends Node3D
## Malla artística WRAD Arms, CC0. Poses y animación de vista solamente.
const SOURCE=preload("res://noche/viewmodel/externos/wrad/arms.glb")
const ESCALA=.09
var sk:Skeleton3D
var iniciales:Dictionary={}
var ids:Dictionary={}
var equipado:=0

func preparar(tipo:int,layer:int)->void:
 equipado=tipo
 var n:=SOURCE.instantiate() as Node3D
 add_child(n)
 n.scale=Vector3.ONE*ESCALA
 sk=n.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
 for i in range(sk.get_bone_count()):
  var k:=sk.get_bone_name(i)
  ids[k]=i
  iniciales[k]=sk.get_bone_pose_rotation(i)
 for node in n.find_children("*","MeshInstance3D",true,false):
  var mesh:=node as MeshInstance3D
  mesh.layers=layer
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var material:=mesh.get_active_material(0).duplicate() as StandardMaterial3D
  material.albedo_texture=preload("res://noche/viewmodel/externos/wrad/brazos_manga.png")
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  material.roughness=.91
  material.albedo_color=Color(.70,.68,.63)
  mesh.set_surface_override_material(0,material)
 pose(Vector3.ZERO,Vector3.ZERO)

func _bone(key:String,v:Transform3D)->void:
 sk.set_bone_global_pose(ids[key],v)

func _basis_y(v:Vector3,referencia:Vector3)->Basis:
 var y:=v.normalized()
 var x:=(referencia-y*referencia.dot(y)).normalized()
 return Basis(x,y,x.cross(y).normalized())

func _arm(lado:String,mu:Vector3,orient:Basis,codo:Vector3,hombro:Vector3,curva:float)->void:
 mu/=ESCALA;codo/=ESCALA;hombro/=ESCALA
 var bra:=_basis_y(codo-hombro,orient.x)
 var ant:=_basis_y(mu-codo,orient.x)
 _bone("shoulder."+lado,Transform3D(bra,hombro-bra.y*1.9239))
 _bone("bicep."+lado,Transform3D(bra,hombro))
 _bone("forearm."+lado,Transform3D(ant,codo))
 _bone("forearm.Twist0."+lado,Transform3D(ant,codo))
 _bone("forearm.Twist1."+lado,Transform3D(ant,codo.lerp(mu,.50)))
 _bone("wrist."+lado,Transform3D(orient,mu))
 var signo:=1. if lado=="r" else -1.
 for f in ["index","middle","ring","pinky"]:
  for i in [1,2,3]:
   var k:="finger_%s%d.%s"%[f,i,lado]
   var fuerza:=curva*(.67 if f=="index" else 1.)*(.88 if i==1 else (.66 if i==2 else .37))
   sk.set_bone_pose_rotation(ids[k],iniciales[k]*Quaternion(Vector3.BACK,signo*fuerza))
 for i in [1,2,3]:
  var k:="finger_thumb%d.%s"%[i,lado]
  sk.set_bone_pose_rotation(ids[k],iniciales[k]*Quaternion(Vector3.BACK,signo*curva*.27))

func pose(mov:Vector3,giro:Vector3)->void:
 if sk==null:return
 var larga:=equipado in [1,4]
 var herramienta:=equipado in [2,3]
 var derecha:=Vector3(.034,-.032,.065) if not larga else Vector3(.090,-.048,.128)
 var izquierda:=Vector3(-.026,-.036,.042) if not larga else Vector3(-.027,-.035,-.34)
 if herramienta:
  derecha=Vector3(.055,-.09,.16);izquierda=Vector3(-.055,-.075,-.115)
 if equipado==5:izquierda=Vector3(-.45,-.35,.2)
 izquierda+=mov
 var orient_r:=Basis(Vector3.RIGHT,Vector3(0,.17,-.985).normalized(),Vector3(0,.985,.17).normalized())
 var orient_l:=Basis(Vector3.RIGHT,Vector3(0,.08,-.997).normalized(),Vector3(0,.997,.08).normalized())
 if larga:orient_l=Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)
 orient_l=Basis.from_euler(giro)*orient_l
 _arm("r",derecha,orient_r,derecha+Vector3(.095,-.17,.11),derecha+Vector3(.15,-.27,.28),1.50)
 _arm("l",izquierda,orient_l,izquierda+Vector3(-.09,-.18,.12),izquierda+Vector3(-.15,-.28,.27),1.14)
