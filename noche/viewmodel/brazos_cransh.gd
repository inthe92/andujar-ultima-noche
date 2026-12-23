extends Node3D
## Viewmodel animado de Cransh, CC BY 4.0. No se recalculan poses de dedos.
const SOURCE=preload("res://noche/viewmodel/externos/cransh/scene.gltf")
const PREFIX="Armature|FPS_Pistol_"
var rig:Node3D
var sk:Skeleton3D
var player:AnimationPlayer
var anclaje:BoneAttachment3D
var arma:Node3D
var clip:=""
var pieza_recarga:MeshInstance3D
var izquierda_anterior:=Vector3.ZERO

func preparar(modelo:Node3D,layer:int,referencia:bool=false)->void:
 rig=SOURCE.instantiate() as Node3D
 add_child(rig)
 rig.rotation.y=PI+.025
 rig.scale=Vector3.ONE*.92
 rig.position=Vector3(-.085,-.055,.53)
 sk=rig.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
 player=rig.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
 for node in rig.find_children("*","MeshInstance3D",true,false):
  var m:=node as MeshInstance3D
  m.layers=layer
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var material:=m.get_active_material(0).duplicate() as StandardMaterial3D
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  material.roughness=.91
  material.albedo_color=Color(.93,.91,.87)
  material.emission_enabled=true
  material.emission_texture=material.albedo_texture
  material.emission=Color.WHITE
  material.emission_energy_multiplier=.025
  m.material_override=material
  if m.name=="Object_95":pieza_recarga=m
  if m.name!="Object_9" and not referencia:m.hide()
 anclaje=BoneAttachment3D.new()
 anclaje.bone_name="PBody_058"
 sk.add_child(anclaje)
 arma=modelo
 if not referencia:
  if arma.get_parent()!=null:arma.get_parent().remove_child(arma)
  anclaje.add_child(arma)
  arma.rotation.y=PI
  arma.scale=Vector3(.92,.83,.80)
  # Ajuste artístico del modelo respecto a la mano animada.
  arma.position=Vector3(0,.086,.005)
 else:arma.hide()
 player.play(PREFIX+"Idle")
 player.advance(0.)
 clip="Idle"

func actualizar(andar:float,recargando:bool,progreso:float,fuego:float)->void:
 var nueva:="Reload_easy" if recargando else ("Fire" if fuego>0. else ("Walk" if andar>.25 else "Idle"))
 if nueva!=clip:
  clip=nueva
  player.play(PREFIX+nueva,0.)
  player.advance(0.)
 if pieza_recarga!=null:pieza_recarga.visible=recargando and progreso>.15 and progreso<.85
 if recargando:
  player.seek(player.get_animation(PREFIX+nueva).length*clampf(progreso,0.,.999),true)
  player.advance(0.)
 elif nueva in ["Idle","Walk"] and not player.is_playing():player.play(PREFIX+nueva,.07)
func pose(_mov:Vector3,_giro:Vector3)->void:
 pass
