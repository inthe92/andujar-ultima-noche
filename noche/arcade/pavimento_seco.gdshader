shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/suelos.gdshaderinc"
uniform sampler2D sheet:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 tex=textureGrad(sheet,repartir(UV,grano),dFdx(UV),dFdy(UV))*COLOR;
 if(tex.a<.5)discard;
 float manchas=texture(grano,world.xz*.073).r*.62+texture(grano,world.xz*.217+.31).g*.38;
 ALBEDO=luz(tex.rgb*mugre(manchas),world,CAMERA_POSITION_WORLD,true)*1.12;
}
