shader_type spatial;
render_mode unshaded,cull_disabled;
// Lava de todos los mapas, con las láminas propias: corriente viva, costra que
// flota y roca quemada en el acantilado.
uniform sampler2D corriente : source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D costra : source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D orilla : source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform bool piedra=false;
uniform float nivel=-9.;
uniform float alcance=156.; // plano lejano de la cámara
uniform vec3 horizonte : source_color = vec3(.40,.095,.040);
uniform float vivo=0.; // 1: río que corre; 0: mar que se mueve despacio
varying vec3 mundo;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){mundo=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float lejos=distance(CAMERA_POSITION_WORLD,mundo);
 vec3 c;
 if(piedra){
  vec3 n=normalize(cross(dFdx(mundo),dFdy(mundo)));vec3 lado=abs(n);
  c=(texture(orilla,mundo.zy/7.).rgb*lado.x+texture(orilla,mundo.xy/7.).rgb*lado.z+texture(orilla,mundo.xz/7.).rgb*lado.y)/(lado.x+lado.y+lado.z);
  float brasa=smoothstep(.22,.5,c.r-c.g*1.2);
  c=c*(.62+.5*nube(mundo.xz*.16))+c*brasa*(.8+.3*sin(TIME*1.3+mundo.x*.3));
  // Resplandor de la lava al pie.
  float pie=1.-smoothstep(nivel,-.5,mundo.y);
  c+=vec3(1.,.28,.05)*pie*(.05+c.r*.75);
 }else{
  // Dos corrientes a distinto paso y desplazadas: la luz de una asoma por los huecos de la otra.
  float paso=mix(.16,1.15,vivo);float t=TIME*paso;float ancho=mix(17.,8.6,vivo);
  vec2 p=mundo.xz;
  vec2 onda=(vec2(nube(p*.11+vec2(0.,-t*.12)),nube(p*.11+vec2(9.,t*.08)))-.5)*mix(5.5,1.5,vivo);
  vec2 a=(p+onda-vec2(0.,t))/ancho;
  vec2 b=(p.yx*mix(vec2(1.,1.),vec2(0.),vivo)+p*mix(0.,1.,vivo)-onda*.7-vec2(0.,t*1.55))/(ancho*1.37)+vec2(.37,.21);
  vec3 ca=texture(corriente,a).rgb;vec3 cb=texture(corriente,b).rgb;
  c=max(ca,cb*.86);
  // Placas de costra a la deriva, más en el mar que en el río.
  vec2 d=p+onda*.5-vec2(0.,t*.62);
  float hay=nube(d*mix(.045,.17,vivo)*vec2(1.,mix(1.,.62,vivo))+3.)*.72+nube(d*mix(.14,.55,vivo))*.28;
  // Dos tamaños de costra, girados y a parches: que no se lea el azulejo.
  float talla=mix(15.,6.4,vivo);
  vec3 cc=mix(texture(costra,d/talla).rgb,texture(costra,mat2(vec2(.55,.835),vec2(-.835,.55))*d/(talla*1.83)+.31).rgb,smoothstep(.44,.56,nube(d*mix(.085,.26,vivo)+17.)));
  float tapa=smoothstep(.0,.05,hay-mix(.47,.63,vivo));
  // Donde la costra acaba, su canto al rojo.
  float canto=smoothstep(.0,.03,hay-mix(.44,.60,vivo))*(1.-tapa);
  c=mix(c,cc*1.12,tapa)+vec3(.55,.12,.01)*canto;
  float calor=smoothstep(.35,.9,c.r-c.b);
  c*=mix(.92,1.10+.10*sin(TIME*1.7+p.x*.4+p.y*.3),calor);
 }
 // Se funde con el horizonte del cielo antes del plano lejano.
 ALBEDO=mix(c,horizonte,smoothstep(.55,.98,lejos/alcance));
}
