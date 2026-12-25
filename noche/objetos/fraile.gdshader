shader_type spatial;
render_mode unshaded,cull_disabled;
// Pedestal del fraile: piedra roja rústica, granito y placa de bronce.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D granito:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
varying vec3 local;
varying flat vec3 cara;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;local=VERTEX;cara=NORMAL;}
void fragment(){
 vec3 n=abs(cara);
 vec2 q=n.y>.8?local.xz:vec2(n.x>n.z?local.z:local.x,-local.y);
 vec4 g=texture(grano,q*.9+cara.xz*.31);
 float tosco=texture(grano,q*2.3+cara.xz*.17).r;
 vec3 c;
 if(COLOR.a<.2){
  // Bloques de 34 por 30 cm partidos a maza: el relieve lo da el grano, no una foto lisa.
  vec2 b=vec2(q.x/.345+.5,(q.y+.2)/.3);
  vec2 f=fract(b);
  float azar=fract(sin(dot(floor(b)+cara.xz*3.,vec2(12.9,78.2)))*4375.5);
  c=mix(vec3(.27,.125,.105),vec3(.50,.27,.225),tosco)*(.82+.36*azar)*(.70+.6*g.g);
  c*=1.-.45*step(.93,max(abs(f.x-.5),abs(f.y-.5))*2.);
 }else if(COLOR.a<.45){
  c=texture(granito,q*vec2(.5,.5)/.60+vec2(.13,.07)).rgb*.55+vec3(.60,.57,.52)*(.24+.34*g.b);
 }else{
  vec2 p=vec2((local.x-.06)/.46,(local.y-1.2)/.40);
  float marco=step(.44,max(abs(p.x),abs(p.y)));
  float renglon=step(.62,fract((p.y+.5)*9.))*step(abs(p.x),.34-.10*fract(sin(floor((p.y+.5)*9.)*7.1)*43.))*step(abs(p.y),.36);
  c=mix(vec3(.33,.22,.14),vec3(.46,.32,.19),g.r)+marco*.09+renglon*.17;
  c=mix(c,vec3(.20,.27,.20),smoothstep(.10,.5,p.y)*g.b*.8);
 }
 c=mix(c,c*vec3(.55,.68,.42),smoothstep(.45,.70,g.b)*(1.-smoothstep(.05,.75,local.y))*.7);
 float relieve=.78+.22*max(0.,dot(cara,normalize(vec3(.44,.57,-.68))));
 ALBEDO=max(luz(c*vec3(1.35,1.18,1.),world,CAMERA_POSITION_WORLD,false),c*vec3(.29,.24,.19))*relieve;
}
