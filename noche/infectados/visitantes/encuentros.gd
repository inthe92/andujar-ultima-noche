extends Node3D
# Figuras de ambientación. No forman parte de la simulación de combate.
const Agente=preload("res://noche/infectados/agente_3d.gd")

func preparar(mesh_sombra):
 for skin in find_children("*","MeshInstance3D",true,false):
  Agente.iluminar(skin,null,1.65)
  skin.visibility_range_end=46.
 for actor in get_children():
  var sombra=MeshInstance3D.new()
  sombra.mesh=mesh_sombra
  sombra.visibility_range_end=46.
  sombra.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  sombra.position.y=.045
  sombra.scale=Vector3(.75,1.,.61)
  actor.add_child(sombra)
