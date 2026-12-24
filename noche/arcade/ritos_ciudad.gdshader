shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D atlas : source_color,filter_linear,repeat_disable;
varying flat float tono;
void vertex(){tono=INSTANCE_CUSTOM.x;}
void fragment(){
 vec4 texel=texture(atlas,(vec2(0.,1.)+UV)/vec2(4.,2.));
 // Marcas pintadas mate: sin fuego ni señal vertical, distintas del botín.
 ALBEDO=mix(vec3(.23,.025,.025),vec3(.62,.085,.045),clamp(max(texel.r,texel.g),0.,1.))*mix(.72,1.0,tono);
 ALPHA=texel.a*.76;
}
