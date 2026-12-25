shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// Rasilla catalana provisional: píxel de 4 cm, hiladas y desgaste por pieza.
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 c=COLOR.rgb;
 float lejos=smoothstep(18.,55.,distance(CAMERA_POSITION_WORLD,world));
 if(COLOR.a>.3&&COLOR.a<.7){
  // Madera: veta a lo largo, nudos y clavos cada par de metros.
  vec2 m=floor(UV*vec2(22.,14.))/vec2(22.,14.);
  float veta=azar(vec2(floor(m.x*1.7),floor(m.y*14.)));
  c*=.66+.44*veta+.16*azar(floor(m*22.));
  vec2 clavo=vec2(abs(fract(m.x/1.2)-.5)*1.2,abs(fract(m.y/.9)-.5)*.9);
  if(clavo.x<.05&&clavo.y>.30&&clavo.y<.37)c=vec3(.10,.09,.09);
 }else if(COLOR.a<.5){
  vec2 m=floor(world.xz*25.)/25.;
  vec2 h=m/vec2(.56,.28);h.x+=mod(floor(h.y),2.)*.5;
  vec2 f=fract(h);
  float junta=step(.07,f.x)*step(.14,f.y);
  float pieza=azar(floor(h));
  c*=mix(mix(.55,.80+.34*pieza,junta),.93,lejos);
  c*=.80+.3*azar(floor(m/3.1)+7.)*azar(floor(m/7.3));
  c*=.94+.12*azar(floor(m*25.));
 }else{
  // Cal vieja con desconchones que dejan ver el ladrillo.
  vec2 m=floor(UV*25.)/25.;
  vec2 h=m/vec2(.30,.09);h.x+=mod(floor(h.y),2.)*.5;
  vec2 f=fract(h);
  vec3 ladrillo=vec3(.50,.23,.15)*(.72+.42*azar(floor(h)))*mix(.5,1.,step(.12,f.x)*step(.24,f.y));
  vec2 g=m*vec2(.55,.8);vec2 k=floor(g);vec2 w=fract(g);w=w*w*(3.-2.*w);
  float mancha=mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);
  mancha+=.16*azar(floor(m*9.));
  c*=.86+.18*azar(floor(m*25.))-.22*step(.80,azar(vec2(floor(m.x*6.),3.)))*azar(floor(m*vec2(6.,.7)));
  if(COLOR.a>.9)c=mix(c,ladrillo,step(.70,mancha));
 }
 vec3 l=luz(c,world,CAMERA_POSITION_WORLD,false)*(.74+.26*abs(dot(n,normalize(vec3(.43,.84,.33)))));
 // El cielo en llamas tiñe lo que mira hacia arriba.
 l+=c*vec3(.25,.125,.095)*(.45+.55*abs(n.y));
 ALBEDO=l;
}
