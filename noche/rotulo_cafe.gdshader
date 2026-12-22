shader_type spatial;
render_mode unshaded,cull_back;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D rotulo : source_color, filter_nearest_mipmap,repeat_disable;
// Recorta en las coordenadas de la imagen el margen blanco original.
uniform vec4 region = vec4(0.057291667,0.252314815,0.884765625,0.495370370);
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 tinta=texture(rotulo,region.xy+UV*region.zw).rgb;
 // Legibilidad discreta de un letrero pintado, no una pantalla emisiva.
 ALBEDO=max(luz(tinta,world,CAMERA_POSITION_WORLD,false),tinta*vec3(.55,.45,.39));
}
