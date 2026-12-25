shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
// Trozos del propio dibujo de la víctima. El alfa del vértice tiñe de carne el canto.
uniform sampler2D skin:source_color,filter_nearest,repeat_disable;
void fragment(){
 vec4 c=texture(skin,UV);
 if(c.a<.4)discard;
 ALBEDO=mix(c.rgb,COLOR.rgb,COLOR.a);
}
