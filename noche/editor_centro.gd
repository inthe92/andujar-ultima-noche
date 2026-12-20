@tool
extends Node3D
# The preview is transient. F6 and the Web game build from the saved markers.
@export_tool_button("Actualizar vista 3D") var refresh=preview
@export_tool_button("Seleccionar andamio") var choose_scaffold=select_scaffold
@export_tool_button("Seleccionar azotea") var choose_roof=select_roof
@export_tool_button("Seleccionar helipuerto") var choose_pad=select_pad
var route
var level
var town

func _ready():
 if Engine.is_editor_hint():preview.call_deferred()

func select_scaffold():
 select_part("Andamio")

func select_roof():
 select_part("Azotea")

func select_pad():
 select_part("Azotea/Helipuerto")

func select_part(path):
 if not Engine.is_editor_hint():return
 var editor=Engine.get_singleton("EditorInterface")
 var node=get_node("Ayuntamiento/Cubierta/"+path)
 editor.get_selection().clear()
 editor.get_selection().add_node(node)
 editor.edit_node(node)

func draw_arena(city):
 level.render(city)

func preview():
 if not Engine.is_editor_hint() or not is_inside_tree():return
 if is_instance_valid(town):
  remove_child(town)
  town.queue_free()
 level=preload("res://noche/centro.gd").new(self,false)
 town=preload("res://andujar/ciudad.gd").new()
 add_child(town)
 town.setup(self)
 town.cam.current=false
