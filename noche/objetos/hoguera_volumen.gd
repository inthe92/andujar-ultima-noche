@tool
extends Sprite3D
## Sprite3D es únicamente un anclaje invisible; el fuego visible es volumétrico; la alternativa usa mallas tridimensionales.
@export var fuego_arcade:bool=false:
 set(value):
  fuego_arcade=value
  if is_node_ready():actualizar_modo()
@export var fuego_volumetrico:bool=true:
 set(value):
  fuego_volumetrico=value
  if is_node_ready():actualizar_modo()
@onready var volumen: MeshInstance3D = $Volumen
@onready var fuego: Node3D = $Fuego3D
var ultimo_tamano:=Vector2.ZERO
static var pixel_mat:ShaderMaterial
var anclaje_original:Material

func _ready():
 anclaje_original=material_override
 ajustar()
 # En edición se puede inspeccionar desde lejos; la partida conserva el límite.
 if Engine.is_editor_hint():
  volumen.visibility_range_end=0.0
 actualizar_modo()
 set_process(Engine.is_editor_hint())

func _process(_delta):
 if Engine.is_editor_hint():ajustar()

func actualizar_modo():
 if not is_instance_valid(volumen) or not is_instance_valid(fuego):return
 if fuego_arcade:
  if pixel_mat==null:
   pixel_mat=ShaderMaterial.new()
   pixel_mat.shader=preload("res://noche/arcade/fuego_pixels.gdshader")
   pixel_mat.set_shader_parameter("frames",load("res://noche/arcade/FuegoPixels.png"))
  material_override=pixel_mat
  volumen.hide()
  fuego.hide()
  for emisor in fuego.get_children():
   if emisor is CPUParticles3D:emisor.emitting=false
  return
 material_override=anclaje_original
 volumen.visible=fuego_volumetrico
 fuego.visible=not fuego_volumetrico
 for emisor in fuego.get_children():
  if emisor is CPUParticles3D:emisor.emitting=not fuego_volumetrico

func ajustar():
 if not is_instance_valid(volumen) or not is_instance_valid(fuego) or texture==null:return
 var tamano=Vector2(texture.get_size())*pixel_size
 if tamano.is_equal_approx(ultimo_tamano):return
 ultimo_tamano=tamano
 volumen.position=Vector3(0.,tamano.y*.5,0.)
 volumen.scale=Vector3(tamano.x,tamano.y,tamano.x)
 fuego.scale=volumen.scale
