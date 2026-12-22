shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D lona : source_color,filter_nearest_mipmap,repeat_disable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 tinta=texture(lona,UV).rgb*COLOR.rgb;
 // El reverso de la lona es más oscuro que la superficie inclinada.
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float arriba=abs(n.y);
 vec3 base=luz(tinta,world,CAMERA_POSITION_WORLD,false);
 // La tela conserva sus franjas incluso en una noche oscura.
 ALBEDO=max(base,tinta*vec3(.37,.32,.34))*mix(.78,1.04,arriba);
}
