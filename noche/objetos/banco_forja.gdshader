shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
varying vec3 local;
void vertex(){local=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 vista=normalize(CAMERA_POSITION_WORLD-world);
 vec3 facing=dot(n,vista)<0.?-n:n;
 float madera=smoothstep(.04,.18,COLOR.r-COLOR.g);
 float veta=texture(grano,vec2(local.x*.93,local.z*15.3+local.y*18.7)).r;
 float mancha=texture(grano,vec2(local.x*.48,local.z*.82+local.y*2.1)).b;
 vec3 c=COLOR.rgb*mix(.92+.14*mancha,.76+.33*veta+.08*mancha,madera);
 float perfil=.67+.33*abs(dot(n,normalize(vec3(.4,.65,-.53))));
 float borde=pow(1.-clamp(dot(facing,vista),0.,1.),4.);
 vec3 tinta=max(luz(c,world,CAMERA_POSITION_WORLD,false),c*vec3(.11,.15,.20))*perfil;
 ALBEDO=tinta+vec3(.07,.10,.12)*borde*(1.-madera)*.21;
}
