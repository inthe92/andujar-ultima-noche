@tool
extends "res://noche/objetos/ollerias/farola.gd"

func _ready():
 # La malla recortada no guarda una copia de las texturas originales.
 # Recuperar el material importado una vez; el padre comparte su shader HDR.
 if poste.mesh.surface_get_material(0)==null:
  var modelo_original=preload("res://noche/objetos/ollerias/FarolaOllerias.glb").instantiate()
  poste.mesh.surface_set_material(0,modelo_original.get_node("Mesh").mesh.surface_get_material(0))
  modelo_original.free()
 super._ready()
