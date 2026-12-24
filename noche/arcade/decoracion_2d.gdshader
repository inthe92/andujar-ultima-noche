shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
uniform sampler2D atlas:source_color,filter_nearest_mipmap,repeat_disable;
uniform float tono=1.;
varying flat float celda;
void vertex(){
 // La vista se selecciona respecto a la orientación local del objeto original,
 // antes de convertir la matriz del plano a billboard de eje Y.
 vec3 local_x=normalize(MODEL_MATRIX[0].xyz);
 vec3 local_z=normalize(MODEL_MATRIX[2].xyz);
 vec3 hacia=CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz;
 float ang=atan(dot(hacia,local_x),dot(hacia,local_z));
 celda=mod(floor(ang/.785398163+.5)+8.,8.);
 vec3 x=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 vec3 z=normalize(cross(x,vec3(0.,1.,0.)));
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(x*length(MODEL_MATRIX[0].xyz),0.),
   vec4(0.,length(MODEL_MATRIX[1].xyz),0.,0.),vec4(z*length(MODEL_MATRIX[2].xyz),0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 cell=vec2(mod(celda,4.),floor(celda/4.));
 vec2 grid=vec2(4.,2.);
 vec2 px=1./vec2(textureSize(atlas,0));
 vec2 uv=clamp((UV+cell)/grid,cell/grid+px*.5,(cell+1.)/grid-px*.5);
 vec4 c=texture(atlas,uv);
 if(c.a<.45)discard;
 ALBEDO=c.rgb*tono;
}
