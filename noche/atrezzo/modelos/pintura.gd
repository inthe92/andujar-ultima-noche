@tool
extends EditorScenePostImport

func _post_import(scene):
 var kind=["CocheRojo","CochePolicia","Furgoneta","Ambulancia112","AmbulanciaSiniestrada"].find(get_source_file().get_file().get_basename())
 var paint=ShaderMaterial.new()
 paint.shader=load("res://noche/atrezzo/modelos/chapa.gdshader")
 var path="res://noche/atrezzo/atlas/"
 paint.set_shader_parameter("profile",load(path+("siniestro.png" if kind>=3 else "calle.png")))
 paint.set_shader_parameter("ends",load(path+"frentes.png"))
 paint.set_shader_parameter("kind",kind)
 for mesh in scene.find_children("*","MeshInstance3D",true,false):
  mesh.material_override=paint
  mesh.visibility_range_end=80.0
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return scene
