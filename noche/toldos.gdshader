shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/ambiente/brisa_urbana.gdshaderinc"
uniform sampler2D lona : source_color,filter_nearest_mipmap,repeat_disable;
uniform float viento : hint_range(0.,1.)=1.;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float cerca=1.-smoothstep(20.,40.,distance(CAMERA_POSITION_WORLD,p));
 VERTEX+=transpose(MODEL_NORMAL_MATRIX)*brisa_urbana(p,TIME)*(.075*COLOR.a*viento*cerca);
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 tinta=texture(lona,UV).rgb*COLOR.rgb;
 // El reverso de la lona es más oscuro que la superficie inclinada.
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float arriba=abs(n.y);
 vec3 base=luz(tinta,world,CAMERA_POSITION_WORLD,false);
 // La tela conserva sus franjas incluso en una noche oscura.
 ALBEDO=max(base,tinta*vec3(.37,.32,.34))*mix(.78,1.04,arriba);
}
