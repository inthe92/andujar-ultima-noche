@tool
extends Sprite3D
## Mantiene los anclajes y los tamaños ya editados en el mapa. Ningún píxel del sprite original es visible.
@export_enum("Naranjo alto", "Naranjo ancho", "Naranjo viejo", "Plátano de sombra", "Contenedor") var familia:int=0
## -1 elige una variante coherente por nombre y altura; desde 0 se puede fijar manualmente.
@export var variante:int=-1
@export var modelos:Array[PackedScene]=[]
var modelo:Node3D
var limite:CollisionShape3D
var bounds:=AABB()
var anterior:=-2
var ultima_medida:=Vector2.ZERO

func _ready():
 actualizar()
 set_process(Engine.is_editor_hint())

func _process(_delta):
 if Engine.is_editor_hint():actualizar()

func medida_original()->Vector2:
 if region_enabled:return region_rect.size*pixel_size
 return Vector2(texture.get_size())*pixel_size if texture else Vector2.ONE

func elegir(medida:Vector2)->int:
 if modelos.is_empty():return -1
 if variante>=0:return clampi(variante,0,modelos.size()-1)
 var semilla=posmod(hash(str(name)),7)
 if familia==4:
  # Conservar una fila de distintos residuos, uno ligeramente dañado.
  match str(name):
   "Contenedor2":return mini(1,modelos.size()-1)
   "Contenedor3":return mini(2,modelos.size()-1)
   "Contenedor4":return mini(4,modelos.size()-1)
  return 0
 if familia==3:return int(semilla==6) % modelos.size()
 if medida.y*absf(scale.y)<2.7:return (2+semilla%2)%modelos.size()
 if familia==2:return 1%modelos.size()
 if familia==1:return int(semilla>=4)%modelos.size()
 return int(semilla==6)%modelos.size()

func actualizar():
 if modelos.is_empty() or not is_inside_tree():return
 var medida=medida_original()
 var indice=elegir(medida)
 if indice<0:return
 if indice!=anterior or not is_instance_valid(modelo):
  if is_instance_valid(modelo):
   remove_child(modelo)
   modelo.queue_free()
  modelo=modelos[indice].instantiate() as Node3D
  if modelo==null:return
  modelo.name="Modelo3D"
  add_child(modelo)
  var mallas:Array[Node]=modelo.find_children("*","MeshInstance3D",true,false)
  if modelo is MeshInstance3D:mallas.push_front(modelo)
  var primera=true
  var inversa=modelo.global_transform.affine_inverse()
  for nodo in mallas:
   var mesh=nodo as MeshInstance3D
   if mesh.mesh==null:continue
   var caja=(inversa*mesh.global_transform)*mesh.get_aabb()
   bounds=caja if primera else bounds.merge(caja)
   primera=false
   mesh.visibility_range_end=visibility_range_end
   # Igual que el original: con las sombras de contacto existentes, sin añadir
   # decenas de casters a la iluminación dinámica de Steam Deck.
   mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  anterior=indice
  ultima_medida=Vector2.ZERO
  if familia==4 and not is_instance_valid(limite):
   var cuerpo=StaticBody3D.new()
   cuerpo.name="Barrera3D"
   add_child(cuerpo)
   limite=CollisionShape3D.new()
   limite.name="Limite"
   limite.shape=BoxShape3D.new()
   limite.add_to_group("obstaculo_centro")
   cuerpo.add_child(limite)
 if not is_instance_valid(modelo) or bounds.size.x<.01 or bounds.size.y<.01:return
 if medida.is_equal_approx(ultima_medida):return
 ultima_medida=medida
 var sx=medida.x/bounds.size.x
 var sy=medida.y/bounds.size.y
 # El sprite era una fachada; el GLB conserva proporción real en profundidad.
 modelo.scale=Vector3(sx,sy,sx)
 modelo.position=Vector3(0.,-bounds.position.y*sy,0.)
 if is_instance_valid(limite):
  limite.position=Vector3(bounds.get_center().x*sx,medida.y*.5,bounds.get_center().z*sx)
  limite.shape.size=Vector3(medida.x,medida.y,maxf(.25,bounds.size.z*sx*.94))
