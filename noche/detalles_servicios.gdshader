shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 v=normalize(CAMERA_POSITION_WORLD-world);
 vec3 facing=dot(n,v)<0.?-n:n;
 vec2 p=vec2(world.x+world.z,world.y);
 vec4 mota=texture(grano,p*vec2(4.5,3.8));
 vec4 fino=texture(grano,p*18.);
 float viejo=1.-COLOR.a;
 float salitre=texture(grano,p*vec2(23.,2.7)).b;
 float oxido=smoothstep(.50,.73,mota.r*.52+mota.g*.28+salitre*.2+viejo*.13);
 vec3 material=COLOR.rgb*(.78+.22*mota.b+.11*fino.r);
 material=mix(material,vec3(.39,.17,.065)*(.73+.37*fino.r),oxido*(.38+.42*viejo));
 float perfil=.60+.40*abs(dot(n,normalize(vec3(.50,.72,-.44))));
 float rim=pow(1.-abs(dot(n,v)),4.);
 vec3 tinta=max(luz(material,world,CAMERA_POSITION_WORLD,false),material*vec3(.12,.15,.19))*perfil;
 ALBEDO=tinta+vec3(.15,.20,.27)*rim*.035*(1.-oxido*.75);
}
