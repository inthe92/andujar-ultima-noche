@tool
extends Node3D

static var material: ShaderMaterial
@onready var poste: MeshInstance3D = $Modelo/Mesh
@onready var luz: Marker3D = $Luz

# Historia atenúa las farolas por separado durante el apagón.
var modulate := Color.WHITE:
 set(value):
  modulate = value
  if is_instance_valid(poste):
   poste.set_instance_shader_parameter("encendida", intensidad())

func intensidad() -> float:
 return smoothstep(.03, 1., modulate.r) * modulate.a

func _ready():
 if not material:
  var original: StandardMaterial3D = poste.mesh.surface_get_material(0)
  material = ShaderMaterial.new()
  material.shader = preload("res://noche/objetos/ollerias/farola.gdshader")
  material.set_shader_parameter("pintura", original.albedo_texture)
  material.set_shader_parameter("relieve", original.normal_texture)
 poste.material_override = material
 poste.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 poste.visibility_range_end = 55.
 poste.set_instance_shader_parameter("encendida", intensidad())
