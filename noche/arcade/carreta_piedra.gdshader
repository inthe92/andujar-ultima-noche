shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/arcade/glifos.gdshaderinc"
// La carreta: piezas que flotan. COLOR.a*16: 0 obsidiana, 1 obsidiana escrita, 2 luz,
// 3 cadena que se pierde hacia delante, 4 basalto de la tarima, 5 hueso, 6 sólo letras.
// UV2: fase de la pieza y cuánto se mueve.
uniform sampler2D obsidiana:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D basalto:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D hueso:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform vec3 frio:source_color=vec3(.56,1.,.90);
uniform float fuerza=1.; // la luz que le queda
uniform float suelta=.03; // cuánto se separan las piezas
varying vec3 loc;
varying float fase;
varying vec3 ojo; // la cámara, vista desde la pieza
vec2 espejo(vec2 p){return abs(mod(p,2.)-1.);} // repite sin costura
void vertex(){
 fase=UV2.x;
 VERTEX+=vec3(.5*sin(TIME*.7+fase*21.),sin(TIME*.9+fase*37.),.5*sin(TIME*.6+fase*53.))*suelta*UV2.y;
 loc=VERTEX;ojo=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));n=dot(n,CAMERA_POSITION_WORLD-world)<0.?-n:n;
 vec3 m=abs(normalize(cross(dFdx(loc),dFdy(loc))));
 int capa=int(COLOR.a*16.+.5);
 // Cada cara escribe derecha para quien la mira; el suelo, para quien va montado.
 vec3 s=sign(ojo-loc);
 vec2 e=m.y>.6?vec2(loc.z,-loc.x):(m.z>m.x?vec2(loc.x*s.z,-loc.y):vec2(-loc.z*s.x,-loc.y));
 float late=smoothstep(.1,1.,.5+.5*sin(TIME*1.5-loc.x*1.7+fase*6.283));
 if(capa==2){
  float k=.72+.28*nubeg(floor(e*64.)/64.*6.+vec2(TIME*.8,-TIME));
  ALBEDO=mix(frio*.55,vec3(.94,1.,.98),smoothstep(.72,1.,k))*k*fuerza;
 }else if(capa==6){
  if(glifo(floor(e*150.)/150./vec2(.105,.14)+vec2(0.,floor(fase*8.)))<.5)discard;
  ALBEDO=frio*(.30+.90*late)*fuerza;
 }else{
  vec3 c;
  if(capa==4)c=texture(basalto,espejo(loc.xz/2.75+vec2(0.,.45))).rgb;
  else if(capa==5)c=texture(hueso,espejo(e/1.3+fase*7.)).rgb;
  else c=texture(obsidiana,espejo(e/1.5+fase*7.)).rgb;
  float vena=smoothstep(.03,.22,min(c.g,c.b)-c.r*1.12);
  if(OUTPUT_IS_SRGB)c=c*1.15+.012;
  float luna=.66+.80*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
  vec3 l=luz(c,world,CAMERA_POSITION_WORLD,false)*luna+c*.55;
  l+=(c*1.6+.004)*frio*max(-n.y*.8+.12,0.)*fuerza;
  l=mix(l,c*.4+frio*(.22+.75*late)*vena,vena*clamp(fuerza,0.,1.));
  if(capa==1){
   float g=glifo(floor(e*150.)/150./vec2(.15,.20)+vec2(0.,floor(fase*8.)));
   l=mix(l,frio*(.35+.95*late),g*clamp(fuerza,0.,1.)*(.15+.85*late));
  }
  if(capa==3){
   float va=smoothstep(3.6,6.2,loc.x);
   if(azarg(floor(loc.xy*32.)+floor(TIME*6.)*.01)<va)discard;
   l=mix(l,frio*fuerza,va);
  }
  ALBEDO=l;
 }
}
