extends RefCounted
# Bóveda de los mapas del Arcade, con arte propio. No añade luces ni toca la ciudad.
const BOVEDA="res://noche/arcade/recursos_propios/cielo/boveda.webp"
const SHADER=preload("res://noche/arcade/cielo_infernal.gdshader")
static func aplicar(origen:Environment)->Environment:
 if origen==null:return origen
 # Evitar mutar el Environment y Sky compartidos con Historia/editor.
 var copia:Environment=origen.duplicate()
 var material=ShaderMaterial.new();material.shader=SHADER
 material.set_shader_parameter("boveda",load(BOVEDA))
 var firmamento=Sky.new();firmamento.sky_material=material
 firmamento.radiance_size=Sky.RADIANCE_SIZE_32
 firmamento.process_mode=Sky.PROCESS_MODE_QUALITY
 copia.sky=firmamento
 return copia
