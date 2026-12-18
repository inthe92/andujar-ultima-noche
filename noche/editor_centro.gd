@tool
extends Node3D
# The preview is transient. F6 and the Web game build from the saved markers.
@export_tool_button("Actualizar vista 3D") var refresh=preview
var route
var level
var town

func _ready():
 if Engine.is_editor_hint():preview.call_deferred()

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
