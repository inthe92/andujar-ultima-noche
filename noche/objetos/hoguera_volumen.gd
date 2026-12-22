@tool
extends Sprite3D
## Sprite3D es únicamente un anclaje invisible; el fuego visible es volumétrico; la alternativa usa mallas tridimensionales.
@export var fuego_volumetrico:bool=true:
 set(value):
  fuego_volumetrico=value
  if is_node_ready():actualizar_modo()
@onready var volumen: MeshInstance3D = $Volumen
@onready var fuego: Node3D = $Fuego3D
var ultimo_tamano:=Vector2.ZERO

func _ready():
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
