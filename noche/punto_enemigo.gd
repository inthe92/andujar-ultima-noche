@tool
extends Marker3D
## Puesto de Historia editable. Su vista previa no se crea en una partida.
@export_enum("Pistola", "Primer testimonio") var aparicion:int=1
@export_enum("Agente rápido:0", "Agente rápido (variante):1", "Cofrade:2", "Policía:4", "Sanitario:5", "Sanitario (romería):6", "Sanitario (variante):7", "Cofrade (romería):8", "Cofrade 1:9", "Cofrade 2:10", "Cofrade 3:11", "Paloma:12", "Tamborilero:13") var tipo:int=0:
 set(value):
  tipo=value
  actualizar_vista.call_deferred()
@export var habilitado:bool=true
## Al morir, este infectado libera parásitos. Solo Historia.
@export var liberar_parasitos:bool=false
@export_enum("Puesto original (busca espacio)", "Posición exacta", "Punto transitable más próximo") var colocacion:int=0
@export var orientar_al_aparecer:bool=false
## Ruta desde la raíz de centro.tscn; vacía si no depende de un objeto del mapa.
@export var referencia:NodePath
@export var origen_referencia:Vector3
@export_enum("Ninguno", "Patrulla inicial", "Ambulancia visible") var condicion:int=0
@export var ver_modelo:bool=true:
 set(value):
  ver_modelo=value
  actualizar_vista.call_deferred()
var vista:Node3D

func _ready():
 if Engine.is_editor_hint():actualizar_vista.call_deferred()

func modelo_ruta()->String:
 var nombre="Cofrade"
 if tipo in [0,1,4]:nombre="Policia"
 elif tipo in [5,6,7]:nombre="Sanitario"
 elif tipo==12:nombre="Paloma"
 elif tipo==13:return "res://noche/infectados/romeria/Tamborilero.glb"
 return "res://noche/infectados/reparto/"+nombre+".glb"

func actualizar_vista():
 if not Engine.is_editor_hint() or not is_inside_tree():return
 if is_instance_valid(vista):
  remove_child(vista)
  vista.queue_free()
 if not ver_modelo:return
 var recurso=load(modelo_ruta()) as PackedScene
 if not recurso:return
 vista=recurso.instantiate() as Node3D
 if not vista:return
 # Sin owner, sin colisiones ni lógica de NPC: solamente una silueta de referencia.
 if tipo in [2,8,9,10,11]:vista.scale=Vector3.ONE*(preload("res://noche/infectados/mordisco.gd").ALTURA_COFRADE/1.697)
 if tipo==12:vista.position.y=1.55
 add_child(vista,false,Node.INTERNAL_MODE_BACK)

func origen(raiz:Node)->Vector3:
 if referencia.is_empty():return global_position
 var nodo=raiz.get_node_or_null(referencia) as Node3D
 if nodo==null:return global_position
 # Respeta tanto el desplazamiento del marcador como el de su objeto asociado.
 return global_position+nodo.global_position-origen_referencia
