shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
vec3 luz_fria(vec3 c,vec3 p,vec3 desde){vec3 s=vec3(0.,max(0.,p.y-2.3),0.);return luz(c,p-s,desde-s,false);}
float azarg(vec2 p){return fract(sin(dot(p,vec2(41.31,289.17)))*24634.6345);}
float nubeg(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azarg(k),azarg(k+vec2(1,0)),w.x),mix(azarg(k+vec2(0,1)),azarg(k+vec2(1,1)),w.x),w.y);}
// Las otras carretas: la de la romería, quemada. COLOR.a*16: 0 madera, 1 toldo, 2 aros
// y hierros, 3 brasas del suelo, 4 barriles. El toldo se quema según pierden vida.
uniform sampler2D lamina:source_color,filter_linear_mipmap,repeat_disable;
uniform float fuerza=1.; // brasa: sube al avisar
uniform float quema=0.; // 0, entera; 1, deshecha
uniform float golpe=0.;
uniform float mecha=0.; // los barriles: 1, a punto
uniform float fase=0.;
varying vec3 loc;
varying vec3 ojo;
void vertex(){
 if(COLOR.a*16.>.5&&COLOR.a*16.<1.5)VERTEX.z+=sin(TIME*7.+VERTEX.x*3.+fase)*.03*smoothstep(1.6,2.6,VERTEX.y);
 loc=VERTEX;ojo=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 int capa=int(COLOR.a*16.+.5);
 vec2 g=floor(loc.xy*46.)/46.+vec2(0.,floor(loc.z*46.)/46.*.8);
 float n=.62*nubeg(g*2.3+fase*3.)+.38*nubeg(g*6.1+fase);
 float late=.75+.25*sin(TIME*6.+loc.x*3.+fase);
 vec3 brasa=mix(vec3(.80,.10,.015),vec3(1.,.55,.13),smoothstep(.3,.9,nubeg(g*4.+vec2(TIME*1.3,-TIME*1.7))));
 vec3 c;float arde=0.;
 if(capa==0||capa==1){
  vec4 t=texture(lamina,UV);if(t.a<.45)discard;
  c=t.rgb;
  if(capa==1){
   // Agujeros comidos por el fuego, con el borde encendido.
   float corte=mix(.34,1.05,quema);if(n<corte)discard;
   arde=1.-smoothstep(corte,corte+.055,n);
   c=mix(c*vec3(.62,.50,.42),c*vec3(.20,.15,.14),1.-smoothstep(corte+.03,corte+.24,n));
  }else{
   if(quema>.92&&n<(quema-.92)*12.5)discard;
   c*=vec3(.58,.50,.48);arde=smoothstep(.60,.70,n)*.55;
  }
 }else if(capa==4){
  c=texture(lamina,UV).rgb;c*=vec3(1.12,.92,.88);
  // Las grietas de la lámina ya son de fuego: que alumbren.
  arde=smoothstep(.62,.85,c.r-c.b)*smoothstep(.34,.55,c.g)*.8;
 }else if(capa==2){if(quema>.92&&n<(quema-.92)*12.5)discard;c=vec3(.085,.068,.062);arde=smoothstep(.56,.68,n)*.7;}
 else{if(quema>.92&&n<(quema-.92)*12.5)discard;c=vec3(.10,.05,.03);arde=.35+.65*smoothstep(.40,.62,n);}
 if(OUTPUT_IS_SRGB)c=c*1.12+.01;
 vec3 no=normalize(cross(dFdx(world),dFdy(world)));no=dot(no,CAMERA_POSITION_WORLD-world)<0.?-no:no;
 float luna=.66+.70*max(0.,dot(no,normalize(vec3(-.52,.62,-.58))));
 vec3 l=luz_fria(c,world,CAMERA_POSITION_WORLD)*luna+c*.38;
 // El fuego de dentro calienta lo que mira hacia él.
 l+=c*vec3(1.7,.52,.12)*(.35+.65*late)*fuerza*(dot(loc.yz-vec2(1.6,0.),ojo.yz-loc.yz)<0.?.9:.12);
 l=mix(l,brasa*(.6+.75*fuerza)*late,clamp(arde*(.55+.45*fuerza),0.,1.));
 // A punto de reventar: al rojo, sin perder el dibujo.
 if(capa==4)l=mix(l,c*vec3(2.1,1.05,.7)+vec3(.30,.07,.01),mecha);
 ALBEDO=mix(l,vec3(1.,.82,.62),golpe*.55);
}
