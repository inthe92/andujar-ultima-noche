shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform bool metal=false;
varying vec3 local;
void vertex(){
 local=VERTEX;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 v=normalize(CAMERA_POSITION_WORLD-world);
 vec3 facing=dot(n,v)<0.?-n:n;
 float suciedad=texture(grano,local.xz*4.5+vec2(local.y*2.7,local.y*.9)).r;
 float veta=texture(grano,vec2(local.x+local.z,local.y)*vec2(8.,3.)).g;
 vec3 tinta=COLOR.rgb*(.76+.30*suciedad);
 if(!metal)tinta*=mix(.72,1.,smoothstep(.0,.19,local.y));
 if(metal && local.y>.765 && abs(n.y)>.75){
  // Acero cepillado en círculos: grano fino en coordenadas del tablero,
  // no brillo de una imagen pegada a la cámara.
  float r=length(local.xz);
  float rayado=.98+.02*sin(r*260.+veta*4.6);
  tinta*=rayado*1.16;
 }
 float perfil=.68+.32*abs(dot(n,normalize(vec3(.44,.67,-.51))));
 vec3 nocturna=max(luz(tinta,world,CAMERA_POSITION_WORLD,false),tinta*vec3(.18,.22,.28))*perfil;
 float rim=pow(1.-clamp(dot(facing,v),0.,1.),3.);
 float calor=texture(heat,(world.xz+vec2(60.5,256.5))/768.).r;
 float relieve=metal?.065:.018;
 vec3 reflejo=vec3(.42,.54,.67)*rim*relieve+vec3(.55,.29,.12)*calor*(metal?.19:.035)*max(.12,abs(n.y));
 ALBEDO=nocturna+reflejo;
}
