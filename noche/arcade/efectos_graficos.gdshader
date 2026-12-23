shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D atlas:source_color,filter_linear,repeat_disable;
varying flat float cuadro;
varying flat float opacidad;
void vertex(){
 cuadro=floor(INSTANCE_CUSTOM.x*255.+.5);
 opacidad=INSTANCE_CUSTOM.y;
}
void fragment(){
 vec2 offset=vec2(mod(cuadro,7.),floor(cuadro/7.));
 vec4 c=texture(atlas,(offset+UV)/vec2(7.,4.));
 ALBEDO=c.rgb;
 ALPHA=c.a*opacidad;
}
