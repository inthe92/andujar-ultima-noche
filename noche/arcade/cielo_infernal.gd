extends RefCounted
# Arte panorámico propio. El cielo no añade luces ni toca materiales urbanos.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const PANORAMA="res://noche/arcade/recursos_propios/cielo_infernal.png"
const SHADER=preload("res://noche/arcade/cielo_infernal.gdshader")
static func aplicar(origen:Environment)->Environment:
 if origen==null:return origen
 var tex=Arte.textura(PANORAMA)
 if tex==null:return origen
 # Evitar mutar el Environment y Sky compartidos con Historia/editor.
 var copia:Environment=origen.duplicate()
 var material=ShaderMaterial.new();material.shader=SHADER
 material.set_shader_parameter("panorama",tex)
 var firmamento=Sky.new();firmamento.sky_material=material
 firmamento.radiance_size=Sky.RADIANCE_SIZE_32
 firmamento.process_mode=Sky.PROCESS_MODE_QUALITY
 copia.sky=firmamento
 return copia
