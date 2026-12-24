extends RefCounted
# Sustitución exclusivamente visual Arcade. El nodo original, su grupo,
# marcador Luz, transformaciones, soportes y colisión de calle no se alteran.
# Texturas ortográficas de la malla original, con las coordenadas originales.
const ARCHIVOS={
 "farola_ollerias": ["res://noche/arcade/recursos_propios/FarolaOllerias2D.png",0.0],
 "aplique_ollerias": ["res://noche/arcade/recursos_propios/FarolaOlleriasCabeza2D.png",.72],
 "farol_soportal": ["res://noche/arcade/recursos_propios/FarolaOlleriasTecho2D.png",(.98+.535091)*.5],
}
static func aplicar(raiz:Node):
 var total=0
 var tris=0
 for grupo in ARCHIVOS:
  var tex=load(ARCHIVOS[grupo][0]) as Texture2D
  if tex==null:
   push_warning("No se pudo cargar sprite farola: "+grupo)
   continue
  for item in raiz.get_tree().get_nodes_in_group(grupo):
   if not raiz.is_ancestor_of(item) or item.has_meta("arcade_farola_2d"):continue
   var poste=item.get_node_or_null("Modelo/Mesh") as MeshInstance3D
   if poste==null or poste.mesh==null or not poste.mesh is ArrayMesh:continue
   var sprite=Sprite3D.new()
   sprite.name="Farola2DArcade"
   sprite.texture=tex
   sprite.pixel_size=1./420.
   sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
   sprite.shaded=false
   sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
   sprite.alpha_scissor_threshold=.4
   sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
   sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   sprite.visibility_range_end=poste.visibility_range_end
   sprite.visibility_range_end_margin=poste.visibility_range_end_margin
   sprite.transform=poste.transform
   sprite.position.y+=float(ARCHIVOS[grupo][1])
   sprite.visible=poste.visible
   poste.get_parent().add_child(sprite)
   tris+=int(poste.mesh.surface_get_array_index_len(0)/3)
   # Eliminar geometría del render y soltar las referencias de esta instancia.
   # El original sigue disponible en Historia y en el editor.
   poste.hide()
   poste.mesh=null
   poste.material_override=null
   item.set_meta("arcade_farola_2d",true)
   total+=1
 raiz.set_meta("arcade_farolas_2d",{"cantidad":total,"tris_antes":tris,"tris_despues":total*2})
 print("ARCADE FAROLAS 2D · ",total," modelos; ",tris," → ",total*2," tris")
