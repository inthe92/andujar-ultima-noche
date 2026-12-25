shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform float suavizado_borde=1.;
// Una textura y una llamada por lote; INSTANCE_CUSTOM.x elige la celda; .y la apaga.
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec2 cuadricula = vec2(6.0,5.0);
varying flat float celda;
varying flat float apagado;
void vertex(){
 celda = floor(INSTANCE_CUSTOM.x * 255.0 + 0.5);
 apagado = INSTANCE_CUSTOM.y;
}
void fragment(){
 vec2 offset=vec2(mod(celda,cuadricula.x),floor(celda/cuadricula.x));
 vec2 uv=(offset+UV)/cuadricula;
 vec2 px=1./vec2(textureSize(atlas,0));
 vec4 texel=borde_sprite(atlas,uv,texture(atlas,uv),offset/cuadricula+px*.5,(offset+1.)/cuadricula-px*.5,suavizado_borde);
 ALBEDO=texel.rgb*mix(vec3(1.),vec3(.58,.52,.66),apagado);
 ALPHA=texel.a;
 ALPHA_SCISSOR_THRESHOLD=0.36;
}
