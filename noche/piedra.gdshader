shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D sheet:source_color,filter_nearest_mipmap,repeat_enable;
uniform bool altar;
uniform bool plain;
uniform bool blade;
uniform bool street;
uniform bool breach;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 if(breach && street && abs(world.x+36.)<1.65 && abs(world.z-108.)<2.8)discard;
 vec2 uv=UV;
 if(blade && !FRONT_FACING)uv.x=(floor(uv.x*4.)+.5)*.5-uv.x;
 vec4 c=COLOR;
 if(!plain)c*=texture(sheet,uv);
 if(c.a<.5)discard;
 ALBEDO=altar?c.rgb*vec3(.96,.84,.74):luz(c.rgb,world,CAMERA_POSITION_WORLD,street);
}
