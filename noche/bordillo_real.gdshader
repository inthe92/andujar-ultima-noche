shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 piedra=texture(grano,world.xz*2.7+vec2(world.y*3.1,.19));
 vec4 fino=texture(grano,world.xz*13.9+vec2(world.y*18.,.53));
 float junta=min(fract(UV.x),1.-fract(UV.x));
 float surco=smoothstep(.011,.048,junta);
 float cantito=smoothstep(.02,.11,min(UV.y,1.-UV.y));
 vec3 base=COLOR.rgb*(.72+.35*piedra.b+.12*fino.r);
 base*=mix(.48,1.,surco)*mix(.77,1.,cantito);
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float arriba=abs(n.y);
 base*=mix(.70,1.10,arriba);
 ALBEDO=luz(base,world,CAMERA_POSITION_WORLD,true);
}
