shader_type spatial;
render_mode unshaded,cull_back;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/apliques_misa.gdshaderinc"
uniform sampler2D rotulo : source_color,filter_linear_mipmap,repeat_disable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 // Selección de la tabla original de la foto, corrigiendo su perspectiva.
 vec2 arriba=mix(vec2(93.,97.),vec2(541.,55.),UV.x);
 vec2 abajo=mix(vec2(94.,145.),vec2(543.,119.),UV.x);
 vec2 at=mix(arriba,abajo,UV.y)/vec2(750.,500.);
 vec3 tinta=texture(rotulo,at).rgb;
 vec3 normal=normalize(cross(dFdx(world),dFdy(world)));
 ALBEDO=max(luz(tinta,world,CAMERA_POSITION_WORLD,false),tinta*vec3(.40,.36,.32))+tinta*luz_apliques_misa(world,normal)*1.45;
}
