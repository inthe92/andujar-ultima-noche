shader_type spatial;
render_mode unshaded, cull_disabled;
// Una textura y una llamada por lote; INSTANCE_CUSTOM.x elige la celda.
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec2 cuadricula = vec2(6.0,5.0);
varying flat float celda;
void vertex(){
 celda = floor(INSTANCE_CUSTOM.x * 255.0 + 0.5);
}
void fragment(){
 vec2 offset=vec2(mod(celda,cuadricula.x),floor(celda/cuadricula.x));
 vec4 texel=texture(atlas,(offset+UV)/cuadricula);
 ALBEDO=texel.rgb;
 ALPHA=texel.a;
 ALPHA_SCISSOR_THRESHOLD=0.36;
}
