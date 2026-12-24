extends RefCounted
const ShaderBorde=preload("res://noche/arcade/borde_enemigo.gdshader")
const ShaderRGBA=preload("res://noche/arcade/borde_enemigo_rgba.gdshader")
static var intensidad:=1.
static func sprite(sp:Sprite3D,alfa_real=false):
 if not sp.texture:return
 var objetivo=ShaderRGBA if alfa_real else ShaderBorde
 var mat=sp.material_override as ShaderMaterial
 if mat==null or mat.shader!=objetivo:
  mat=ShaderMaterial.new();mat.shader=objetivo;sp.material_override=mat
 var uv=Vector4(0,0,1,1)
 if sp.region_enabled:
  var rect=sp.region_rect;var tam=Vector2(sp.texture.get_size())
  uv=Vector4(rect.position.x/tam.x,rect.position.y/tam.y,rect.size.x/tam.x,rect.size.y/tam.y)
 var fijo=sp.billboard==BaseMaterial3D.BILLBOARD_FIXED_Y
 var firma=[sp.texture.get_instance_id(),uv,sp.alpha_scissor_threshold,intensidad,fijo]
 if mat.get_meta("borde_firma",[])==firma:return
 mat.set_meta("borde_firma",firma)
 mat.set_shader_parameter("skin",sp.texture)
 mat.set_shader_parameter("region",uv)
 mat.set_shader_parameter("cutoff",.02 if alfa_real else sp.alpha_scissor_threshold)
 mat.set_shader_parameter("suavizado_borde",intensidad)
 mat.set_shader_parameter("billboard",fijo)
