shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
// Un lote fijo. Los 96 dibujos comparten textura, sin luces ni partículas.
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
varying flat float cuadro;
varying flat float opacidad;
void vertex(){
 cuadro=floor(INSTANCE_CUSTOM.x*255.0+0.5);
 opacidad=INSTANCE_CUSTOM.y;
}
void fragment(){
 vec2 celda=vec2(mod(cuadro,8.0),floor(cuadro/8.0));
 vec2 uv=(celda+UV)/vec2(8.0,12.0);
 vec4 texel=texture(atlas,uv);
 ALBEDO=texel.rgb;
 ALPHA=texel.a*opacidad;
}
