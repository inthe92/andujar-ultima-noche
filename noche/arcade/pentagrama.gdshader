shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D atlas : source_color,filter_linear,repeat_disable;
varying flat float cuadro;
varying flat float opacidad;
void vertex(){
 cuadro=floor(INSTANCE_CUSTOM.x*255.+.5);
 opacidad=INSTANCE_CUSTOM.y;
}
void fragment(){
 vec2 offset=vec2(mod(cuadro,4.),floor(cuadro/4.));
 // El píxel de margen transparente aísla los fotogramas de sus vecinos.
 vec4 texel=texture(atlas,(offset+UV)/vec2(4.,2.));
 ALBEDO=texel.rgb;
 ALPHA=texel.a*opacidad;
}
