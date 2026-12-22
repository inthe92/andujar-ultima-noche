shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
varying vec3 local;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;local=VERTEX;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float hierro=step(.51,COLOR.a);
 float piedra=step(.18,COLOR.a)*(1.-hierro);
 vec2 p=vec2(world.x+world.z*.8,world.y);
 vec3 g=texture(grano,p*3.2).rgb;
 vec3 fino=texture(grano,p*18.).rgb;
 float mancha=texture(grano,p*.84).b;
 vec3 c=COLOR.rgb*(.78+.38*g.r+.18*fino.g);
 float verdin=smoothstep(.34,.66,mancha)*(.40+.60*(1.-smoothstep(.15,.72,local.y)))*(1.-hierro);
 c=mix(c,c*vec3(.39,.51,.31),verdin*.85);
 float desgaste=smoothstep(.66,.83,fino.r)*(1.-hierro);
 c=mix(c,c*.64,desgaste*.21);
 c=mix(c,c*vec3(.68,.53,.39),hierro*smoothstep(.62,.85,g.g)*.55);
 float relieve=.76+.24*abs(dot(n,normalize(vec3(.44,.57,-.68))));
 vec3 night=max(luz(c,world,CAMERA_POSITION_WORLD,false),c*vec3(.29,.21,.16))*relieve;
 night+=c*(.038+piedra*.040)*(1.-hierro);
 ALBEDO=night;
}
