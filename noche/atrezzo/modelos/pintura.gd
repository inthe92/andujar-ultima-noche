@tool
extends EditorScenePostImport

func _post_import(scene):
 for mesh in scene.find_children("*","MeshInstance3D",true,false):
  var paint=mesh.get_active_material(0)
  paint.vertex_color_use_as_albedo=true
  paint.vertex_color_is_srgb=true
  mesh.visibility_range_end=80.0
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return scene
