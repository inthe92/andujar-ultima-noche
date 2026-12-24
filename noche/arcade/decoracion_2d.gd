extends RefCounted
# Sustitución visual de bancos y caballos estáticos de Arcade; deja los nodos,
# la geometría de colisión, sombras de contacto, escala y posición originales.
const ROOT="res://noche/arcade/recursos_propios/"
const CONFIG={
 "BancoForja": [Vector2(256,176),112.,.80],
 "CaballoCastano": [Vector2(384,144),96.,1.0],
 "CaballoTordo": [Vector2(384,144),96.,1.0],
}
static func aplicar(raiz:Node):
 var recursos={}
 var cantidad=0
 var tris=0
 for grupo in ["banco_3d","caballo_3d"]:
  for item in raiz.get_tree().get_nodes_in_group(grupo):
   if not raiz.is_ancestor_of(item) or not item is MeshInstance3D or not item.mesh is ArrayMesh:continue
   if item.has_meta("arcade_decor_2d") or item.is_in_group("vehiculo_centro"):continue
   var alias=item.scene_file_path.get_file().get_basename()
   if not CONFIG.has(alias):continue
   if not recursos.has(alias):
    var tex=load(ROOT+alias+"8D.png") as Texture2D
    if not tex:continue
    var c=CONFIG[alias]
    if Vector2(tex.get_size())!=c[0]*Vector2(4.,2.):continue
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://noche/arcade/decoracion_2d.gdshader")
    mat.set_shader_parameter("atlas",tex)
    mat.set_shader_parameter("tono",c[2])
    var quad=QuadMesh.new()
    quad.size=c[0]/c[1]
    quad.material=mat
    recursos[alias]=quad
   var plano=MeshInstance3D.new()
   plano.name="Decoracion2DArcade"
   plano.mesh=recursos[alias]
   # La rasterización deja 5px transparentes bajo el pie.
   plano.position.y=(CONFIG[alias][0].y*.5-5.)/CONFIG[alias][1]+item.mesh.get_aabb().position.y
   plano.visibility_range_end=item.visibility_range_end
   plano.visibility_range_end_margin=item.visibility_range_end_margin
   plano.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   # Permitir frustum culling correcto incluso cuando el plano gira en shader.
   plano.extra_cull_margin=1.5
   item.add_child(plano)
   for i in item.mesh.get_surface_count():
    var idx=item.mesh.surface_get_array_index_len(i)
    tris+=int((idx if idx>0 else item.mesh.surface_get_array_len(i))/3)
   item.mesh=null
   item.material_override=null
   item.set_meta("arcade_decor_2d",true)
   cantidad+=1
 raiz.set_meta("arcade_decor_2d",{"cantidad":cantidad,"tris_antes":tris,"tris_despues":cantidad*2})
 print("ARCADE DECORACIÓN 2D · ",cantidad," modelos; ",tris," → ",cantidad*2," tris")
