shader_type spatial;

uniform sampler2D pintura : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap_anisotropic;
instance uniform float encendida = 1.;
instance uniform float energia_hdr = 6.5;
instance uniform bool mural = false;
varying float altura;

void vertex() {
 altura = VERTEX.y;
 // El aplique conserva la linterna y remata el fuste a la altura de la ménsula.
 if (mural && altura < .46) {
  VERTEX = vec3(0., .46, 0.);
 }
}

void fragment() {
 vec3 tinta = texture(pintura, UV).rgb;
 ALBEDO = tinta;
 NORMAL_MAP = texture(relieve, UV).rgb;
 ROUGHNESS = .72;
 METALLIC = .3;
 // El cristal y los barrotes comparten textura. Excluir las cintas del fuste.
 float cristal = smoothstep(.57, .62, altura) * smoothstep(.15, .43, tinta.r);
 float reflejo = smoothstep(.20, .66, altura) * encendida;
 vec3 hierro = tinta * (vec3(.32, .43, .52) + vec3(.92, .48, .17) * reflejo);
 // Radiancia lineal por encima de 1. El hierro queda por debajo del umbral de glow.
 EMISSION = mix(hierro, tinta * vec3(.79, .41, .14) * energia_hdr, cristal * encendida);
}
