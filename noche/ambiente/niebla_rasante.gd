extends MeshInstance3D
## Capa de bruma de altura limitada. Un draw call y 4/6/8 muestras según perfil.
var material:ShaderMaterial
var fx
var ultimo_atlas:=-1
var ultimo_valor:=Vector3(-1.,-1.,-1.)

func preparar(ambiente,cam:Camera3D):
 fx=ambiente
 name="NieblaRasante"
 var plano:=QuadMesh.new()
 plano.size=Vector2(2.,2.)
 material=ShaderMaterial.new()
 material.shader=preload("res://noche/ambiente/niebla_rasante.gdshader")
 material.render_priority=1
 material.set_shader_parameter("nubes",preload("res://noche/ambiente/niebla_ruido.png"))
 material.set_shader_parameter("calor",fx.get_parent().city.heat)
 plano.material=material
 mesh=plano
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 extra_cull_margin=1000.
 cam.add_child(self)
 actualizar()

func actualizar():
 visible=fx.niebla_rasante and fx.densidad_rasante>.001
 if not visible:return
 var v:=Vector3(fx.densidad_rasante,fx.altura_rasante,fx.velocidad_rasante)
 if v!=ultimo_valor:
  ultimo_valor=v
  material.set_shader_parameter("densidad",v.x)
  material.set_shader_parameter("altura",v.y)
  material.set_shader_parameter("velocidad",v.z)
 var atlas:=get_viewport().positional_shadow_atlas_size
 if atlas!=ultimo_atlas:
  ultimo_atlas=atlas
  material.set_shader_parameter("pasos",4 if atlas<=512 else 8 if atlas>=2048 else 6)
