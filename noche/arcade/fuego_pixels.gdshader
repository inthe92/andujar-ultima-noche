shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
uniform sampler2D frames:source_color,filter_nearest,repeat_disable;
void vertex(){
 vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 VERTEX=right*VERTEX.x+vec3(0.,VERTEX.y,0.);
}
void fragment(){
 float phase=dot(MODEL_MATRIX[3].xz,vec2(.73,.41));
 float f=mod(floor(TIME*14.+phase),12.);
 vec2 uv=(UV+vec2(mod(f,4.),floor(f/4.)))/vec2(4.,3.);
 vec4 c=texture(frames,uv);
 if(c.a<.5)discard;
 ALBEDO=c.rgb;
}
