shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D sheet:source_color,filter_nearest_mipmap,repeat_enable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 tex=texture(sheet,UV)*COLOR;
 if(tex.a<.5)discard;
 ALBEDO=luz(tex.rgb,world,CAMERA_POSITION_WORLD,true)*1.12;
}
