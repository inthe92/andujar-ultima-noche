shader_type spatial;
render_mode unshaded,cull_disabled;
varying float phase;
void vertex(){
 phase=COLOR.r*6.283;
 VERTEX.x+=sin(TIME*7.+phase)*UV.y*.019;
 VERTEX.z+=cos(TIME*5.5+phase)*UV.y*.010;
 VERTEX.y+=sin(TIME*11.+phase)*UV.y*.008;
}
void fragment(){
 float t=clamp(UV.y,0.,1.);
 vec3 flame=mix(vec3(1.,.35,.04),vec3(1.,.83,.34),(1.-smoothstep(.14,.75,t)));
 float f=.95+.10*sin(TIME*9.+phase);
 ALBEDO=flame*1.8;
 EMISSION=flame*(3.25*f);
}
