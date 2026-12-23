extends Node3D
## Pose de agarre authored del artista, sin reconstruir dedos. La escopeta
## principal conserva la malla de Dexter. Los movimientos son de vista.
const SOURCE=preload("res://noche/viewmodel/externos/shotgun_pose/shotgun.glb")
var rig:Node3D
var sk:Skeleton3D
var pose_l:Transform3D
var pose_ik:Transform3D
var idx_l:int
var idx_ik:int
var triangulos_derecha:=0
var triangulos_originales:=0

func preparar(_kind:int,layer:int)->void:
 rig=SOURCE.instantiate() as Node3D
 add_child(rig)
 rig.scale=Vector3.ONE*.52
 # Encajar la mano que ya sujeta el arma del artista en la empuñadura
 # de la escopeta de atrezzo; el antebrazo entra desde atrás.
 rig.position=Vector3(-.019,.008,-.132)
 sk=rig.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
 idx_l=sk.find_bone("Hand_L")
 idx_ik=sk.find_bone("IK_Hand_Cntrl_L")
 pose_l=sk.get_bone_global_pose(idx_l)
 pose_ik=sk.get_bone_global_pose(idx_ik)
 for node in rig.find_children("*","MeshInstance3D",true,false):
  var m:=node as MeshInstance3D
  if m.name!="FPArms":m.hide();continue
  var original=m.get_active_material(0)
  m.mesh=solo_derecha(m)
  m.layers=layer
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var material:=original.duplicate() as StandardMaterial3D
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  material.roughness=.91
  material.albedo_color=Color(.95,.94,.91)
  material.emission_enabled=true
  material.emission_texture=material.albedo_texture
  material.emission=Color.WHITE
  material.emission_energy_multiplier=.025
  m.material_override=material

# Se retiran solo los triángulos de la malla de la izquierda, usando los
# pesos del esqueleto original. No se hunden los huesos ni se recortan dedos.
func solo_derecha(m:MeshInstance3D)->ArrayMesh:
 var original=m.mesh
 var salida=ArrayMesh.new()
 for cara in original.get_surface_count():
  var a=original.surface_get_arrays(cara)
  var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
  var huesos=a[Mesh.ARRAY_BONES]
  var pesos=a[Mesh.ARRAY_WEIGHTS]
  var idx:PackedInt32Array=a[Mesh.ARRAY_INDEX]
  var stride:int=huesos.size()/vertices.size()
  var valor:=PackedFloat32Array();valor.resize(vertices.size())
  for i in vertices.size():
   var total=0.
   for j in stride:
    var k=i*stride+j
    var n=String(m.skin.get_bind_name(huesos[k]))
    if "_R" in n or ".R" in n:total+=pesos[k]
   valor[i]=total
  var seleccion:=PackedInt32Array()
  triangulos_originales+=idx.size()/3
  for i in range(0,idx.size(),3):
   if (valor[idx[i]]+valor[idx[i+1]]+valor[idx[i+2]])/3.>.5:
    seleccion.append_array(PackedInt32Array([idx[i],idx[i+1],idx[i+2]]))
  triangulos_derecha+=seleccion.size()/3
  a[Mesh.ARRAY_INDEX]=seleccion
  var flags=original.surface_get_format(cara)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
  salida.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},flags)
  salida.surface_set_material(cara,original.surface_get_material(cara))
 return salida

func pose(mov:Vector3,_giro:Vector3)->void:
 # La postura de dedos y muñecas permanece como la diseñó el artista; el
 # movimiento de recarga se expresa con el equipo completo y sus animaciones.
 # No se inventan posiciones de dedos ni se deforma la anatomía.
 pass
