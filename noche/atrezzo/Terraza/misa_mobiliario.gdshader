shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform sampler2D logo_mesa:filter_linear_mipmap,repeat_disable;
uniform int tipo_mueble=0;
varying vec3 local;
void vertex(){local=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float desgaste=texture(grano,vec2(world.x+world.z,world.y)*2.).r;
 vec3 tinta=COLOR.rgb*(.82+.24*desgaste);
 // Tampografía tomada de la mesa fotografiada; solo en la cara superior.
 if(tipo_mueble==0 && local.y>.751 && abs(n.y)>.9){
  vec2 p=local.xz;
  for(int i=0;i<2;i++){
   vec2 q=(i==0?p:-p)-vec2(.258,.258);
   vec2 uv=vec2(q.y,-q.x)/vec2(.105,.103)+.5;
   if(all(greaterThan(uv,vec2(0.))) && all(lessThan(uv,vec2(1.)))){
    float m=texture(logo_mesa,uv).r;
    tinta=mix(tinta,vec3(.69,.69,.65),m*.89);
   }
  }
 }
 float perfil=.66+.34*abs(dot(n,normalize(vec3(.4,.6,.7))));
 vec3 vista=normalize(CAMERA_POSITION_WORLD-world);
 vec3 facing=dot(n,vista)<0.?-n:n;
 float rim=pow(1.-clamp(dot(facing,vista),0.,1.),3.);
 float satinado=tipo_mueble<2?.017:0.;
 ALBEDO=max(luz(tinta,world,CAMERA_POSITION_WORLD,false),tinta*vec3(.20,.22,.26))*perfil+vec3(.64,.74,.92)*rim*satinado;
}
