@tool
extends Node3D

static var material: ShaderMaterial
@export_range(0., 16., .1) var energia_hdr:=6.5:
 set(value):
  energia_hdr=value
  if is_instance_valid(poste):
   poste.set_instance_shader_parameter("energia_hdr",energia_hdr)

@onready var poste: MeshInstance3D = $Modelo/Mesh
@onready var luz: Marker3D = $Luz

# Historia atenúa las farolas por separado durante el apagón.
var modulate := Color.WHITE:
 set(value):
  modulate = value
  if is_instance_valid(poste):
   poste.set_instance_shader_parameter("encendida", intensidad())

# El controlador de la red sólo multiplica el estado de Historia, no lo pisa.
var pulso_red:=1.:
 set(v):
  pulso_red=v
  if is_instance_valid(poste):poste.set_instance_shader_parameter("encendida",intensidad())

func intensidad() -> float:
 return smoothstep(.03, 1., modulate.r) * modulate.a * pulso_red

func _ready():
 if not material:
  var original: StandardMaterial3D = poste.mesh.surface_get_material(0)
  material = ShaderMaterial.new()
  material.shader = preload("res://noche/objetos/ollerias/farola.gdshader")
  material.set_shader_parameter("pintura", original.albedo_texture)
  material.set_shader_parameter("relieve", original.normal_texture)
 poste.material_override = material
 poste.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 poste.visibility_range_end = 50.
 poste.lod_bias = .65
 poste.set_instance_shader_parameter("energia_hdr",energia_hdr)
 poste.set_instance_shader_parameter("mural",is_in_group("aplique_ollerias"))
 poste.set_instance_shader_parameter("encendida", intensidad())
