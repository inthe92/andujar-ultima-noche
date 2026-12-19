shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest_mipmap, repeat_disable;
uniform bool breach;
varying vec2 tile;
varying float distance_to_eye;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 vec4 rect=INSTANCE_CUSTOM;
 tile=(rect.xy+UV*rect.zw)/1254.;
 if(rect.x==311.){
  p+=(mat3(MODEL_MATRIX)*vec3(VERTEX.x,0.,-VERTEX.y));
 }else{
  vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
  p+=right*VERTEX.x*length(MODEL_MATRIX[0].xyz);
  p.y+=(VERTEX.y+.5)*length(MODEL_MATRIX[1].xyz);
 }
 distance_to_eye=distance(p,CAMERA_POSITION_WORLD);
 vec3 pivot=MODEL_MATRIX[3].xyz;
 if(breach && abs(pivot.x+36.)<1.88 && abs(pivot.z-108.)<3.)p=pivot;
 p=mix(p,pivot, smoothstep(11.,14.,distance(pivot,CAMERA_POSITION_WORLD)));
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec4 ink=texture(atlas,tile);
 if(ink.a<.47)discard;
 ALBEDO=ink.rgb*(vec3(.69,.66,.72)-.29*smoothstep(3.,16.,distance_to_eye));
}
