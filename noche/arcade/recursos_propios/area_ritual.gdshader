shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
// Un atlas; datos por instancia: fotograma normalizado y opacidad.
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
varying flat float frame;
varying flat float fade;
void vertex(){
 frame=floor(INSTANCE_CUSTOM.x*255.+.5);
 fade=INSTANCE_CUSTOM.y;
}
void fragment(){
 vec2 grid=vec2(6.0,4.0);
 vec2 offset=vec2(mod(frame,grid.x),floor(frame/grid.x));
 vec2 px=.5/vec2(textureSize(atlas,0));
 vec2 uv=clamp((offset+UV)/grid,offset/grid+px,(offset+1.)/grid-px);
 vec4 t=texture(atlas,uv);
 ALBEDO=t.rgb;
 ALPHA=t.a*fade;
 if(ALPHA<.018){discard;}
}
