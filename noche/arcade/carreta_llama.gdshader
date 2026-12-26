shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// Llama con rostro: siempre de cara a quien mira, de pie.
uniform sampler2D lamina:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec4 sitio=vec4(0.,0.,1.,1.);
uniform float fuerza=1.;
uniform float brasa=0.; // 1, la llama de las otras carretas
varying float fase;
void vertex(){
 vec3 c=MODEL_MATRIX[3].xyz;vec3 v=normalize(vec3(CAMERA_POSITION_WORLD.x-c.x,0.,CAMERA_POSITION_WORLD.z-c.z));fase=c.z*3.;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(cross(vec3(0.,1.,0.),v),0.),vec4(0.,1.,0.,0.),vec4(v,0.),vec4(c,1.));
}
void fragment(){
 vec2 q=UV;float alto=1.-q.y;
 q.x+=alto*alto*(.05*sin(TIME*5.+fase+q.y*9.)+.025*sin(TIME*9.3+q.y*17.));q.y=clamp(q.y+.012*sin(TIME*6.+fase),0.,1.);
 if(q.x<0.||q.x>1.)discard;
 vec4 t=texture(lamina,sitio.xy+q*sitio.zw);
 t.rgb=mix(t.rgb,t.gbr*vec3(1.05,.0,.0)+vec3(0.,.44,.09)*pow(t.g,1.6)+vec3(.0,.28,.22)*pow(t.r,1.4),brasa);
 ALBEDO=t.rgb*t.a*(.70+.22*sin(TIME*7.+fase)*sin(TIME*3.1))*fuerza;
}
