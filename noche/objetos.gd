extends RefCounted

# Every sprite remains a separate scene instance. Only textures and materials
# are shared. Offsets in the sprite scenes anchor the trunk/foot to its origin.
const INK=preload("res://noche/objeto.gdshader")
const SHADOW_WIDTH={"Arbolado":2.4,"Farolas":1.12,"Bancos":1.95,"Fuentes":2.64,"Suministros":.86,"Campanas":1.35}
const TINT=["ffcf64","81ebd5","ff7154","7df8ee"]

static func dress(layout,heat):
 var gradient=Gradient.new()
 gradient.set_color(0,Color(.018,.012,.036,.87))
 gradient.set_color(1,Color(.018,.012,.036,0))
 var tex=GradientTexture2D.new()
 tex.width=64
 tex.height=64
 tex.fill=GradientTexture2D.FILL_RADIAL
 tex.fill_from=Vector2(.5,.5)
 tex.fill_to=Vector2(.5,0.)
 tex.gradient=gradient
 var materials={}
 # Los GLB nuevos se importaban con PBR oscuro, sin el rebote del mapa.
 var materiales_modelos={}
 for item in layout.get_tree().get_nodes_in_group("modelo_3d_sustituto"):
  if layout.get_parent().is_ancestor_of(item) and item.has_method("aplicar_luz"):
   item.aplicar_luz(heat,materiales_modelos)
 for bench in layout.get_node("Bancos").get_children():
  if not bench.is_in_group("banco_3d") or not bench is MeshInstance3D:continue
  if bench.material_override is ShaderMaterial:bench.material_override.set_shader_parameter("heat",heat)
  var shadow=Sprite3D.new()
  shadow.texture=tex
  shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  shadow.position.y=.018
  shadow.rotation.x=-PI*.5
  shadow.pixel_size=2.2/64.
  shadow.scale.y=.45
  shadow.visibility_range_end=38.
  bench.add_child(shadow)
 for group in ["Arbolado","Farolas","Bancos","Fuentes","Surtidores","Suministros","Campanas"]:
  var props=preload("res://noche/centro.gd").fixtures(layout,group)
  for item in props:
   if item.is_in_group("modelo_3d_sustituto"):continue
   var bell=group=="Campanas"
   var key=group+str(item.get_meta("objetivo")) if bell else group+str(item.texture.resource_path)
   if not materials.has(key):
    var ink=ShaderMaterial.new()
    ink.shader=INK
    ink.set_shader_parameter("sheet",item.texture)
    ink.set_shader_parameter("heat",heat)
    ink.set_shader_parameter("noche_cine",1.)
    ink.set_shader_parameter("lamp",group=="Farolas")
    ink.set_shader_parameter("fixed_plane",group=="Farolas")
    ink.set_shader_parameter("crossed",group=="Farolas")
    ink.set_shader_parameter("water",group in ["Surtidores","Fuentes"])
    ink.set_shader_parameter("reward",bell or group=="Suministros")
    ink.set_shader_parameter("bell",bell)
    if bell:ink.set_shader_parameter("tint",Color(TINT[item.get_meta("objetivo")]))
    materials[key]=ink
   item.material_override=materials[key]
  if not SHADOW_WIDTH.has(group):continue
  var bases=props
  if group=="Farolas":bases=props+preload("res://noche/centro.gd").farolas_ollerias(layout)
  for item in bases:
   var contact=Sprite3D.new()
   contact.texture=tex
   contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   contact.position.y=.012 if item.is_in_group("farola_ollerias") else .045
   contact.rotation.x=-PI*.5
   contact.pixel_size=SHADOW_WIDTH[group]/64.
   contact.visibility_range_end=38.
   item.add_child(contact)
  if group=="Farolas" and props:
   var lamps=preload("res://noche/ambiente/faroles.gd").new()
   layout.get_parent().add_child(lamps)
   lamps.setup(props)
 # Optional hand-placed props, never tied to a particular map folder.
 for item in layout.get_tree().get_nodes_in_group("atrezzo"):
  if not layout.get_parent().is_ancestor_of(item) or not item is Sprite3D or item.is_in_group("modelo_3d_sustituto"):continue
  var fixed=item.billboard==BaseMaterial3D.BILLBOARD_DISABLED
  var glow=item.get_meta("luminoso",false)
  var mask=item.get_meta("mascara",0)
  var key="atrezzo:"+str(mask)+item.texture.resource_path+str(fixed)+str(glow)
  if not materials.has(key):
   var ink=ShaderMaterial.new()
   ink.shader=INK
   ink.set_shader_parameter("sheet",item.texture)
   ink.set_shader_parameter("heat",heat)
   ink.set_shader_parameter("noche_cine",1.)
   ink.set_shader_parameter("mascara",mask)
   ink.set_shader_parameter("fixed_plane",fixed)
   ink.set_shader_parameter("lamp",glow)
   materials[key]=ink
  item.material_override=materials[key]

 # Los ocho caballos son mallas acostadas, no sprites orientados a cámara.
 for caballo in layout.get_tree().get_nodes_in_group("caballo_3d"):
  if not layout.get_parent().is_ancestor_of(caballo):continue
  if caballo.material_override is ShaderMaterial:caballo.material_override.set_shader_parameter("heat",heat)
  var sombra=Sprite3D.new()
  sombra.name="SombraContacto"
  sombra.texture=tex
  sombra.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  sombra.position.y=.016
  sombra.rotation.x=-PI*.5
  sombra.pixel_size=3.0/64.
  sombra.scale.y=.57
  sombra.visibility_range_end=38.
  caballo.add_child(sombra)
 # Verja de San Miguel: un material de piedra y hierro para todos los tramos.
 for item in layout.get_tree().get_nodes_in_group("verja_san_miguel_3d"):
  if layout.get_parent().is_ancestor_of(item) and item.material_override is ShaderMaterial:
   item.material_override.set_shader_parameter("heat",heat)
 # Fraile de piedra del parque y su pedestal.
 for item in layout.get_tree().get_nodes_in_group("fraile_3d"):
  if layout.get_parent().is_ancestor_of(item):item.material_override.set_shader_parameter("heat",heat)
 # Dos mallas reutilizadas para las mesas metálicas y sillas monobloc.
 for item in layout.get_tree().get_nodes_in_group("terraza_3d"):
  if layout.get_parent().is_ancestor_of(item) and item.material_override is ShaderMaterial:
   item.material_override.set_shader_parameter("heat",heat)
 # Modelos reales del mobiliario de Misa de Sie7e: iluminación nocturna.
 for item in layout.get_tree().get_nodes_in_group("misa_terraza_3d"):
  if not layout.get_parent().is_ancestor_of(item):continue
  var modelo=item.get_node_or_null("Modelo")
  if modelo and modelo.material_override is ShaderMaterial:
   modelo.material_override.set_shader_parameter("heat",heat)
 # Material compartido de los coches: misma textura, pero iluminada por el mapa nocturno.
 for coche in layout.get_tree().get_nodes_in_group("vehiculo_centro"):
  if not layout.get_parent().is_ancestor_of(coche):continue
  for mesh in coche.find_children("*","MeshInstance3D",true,false):
   var mat=mesh.material_override
   if mat is ShaderMaterial and mat.shader==preload("res://noche/atrezzo/modelos/chapa.gdshader"):
    mat.set_shader_parameter("heat",heat)
    mat.set_shader_parameter("noche_cine",1.)
