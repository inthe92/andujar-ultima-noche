shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// luz() enciende ventanas en lo azulado que pase de 2,4 m; aquí no hay casas.
vec3 luz_fria(vec3 c,vec3 p,vec3 desde){vec3 s=vec3(0.,max(0.,p.y-2.3),0.);return luz(c,p-s,desde-s,false);}
#include "res://noche/arcade/glifos.gdshaderinc"
// La carreta: piezas que flotan. COLOR.a*16: 0 obsidiana, 1 obsidiana escrita, 2 luz,
// 3 cadena que se pierde hacia delante, 4 basalto de la tarima, 
// 7 obsidiana de los costados, 8 hueso del remate.
// UV2: fase de la pieza y cuánto se mueve.
uniform sampler2D obsidiana:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D basalto:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D hueso:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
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
  ALBEDO=mix(frio*.55,vec3(.94,1.,.98),smoothstep(.72,1.,k))*k*fuerza*.8;
 }else{
  vec3 c;
  if(capa==4)c=texture(basalto,espejo(loc.xz/3.1+vec2(0.,.5))).rgb;
  else if(capa==7)c=texture(obsidiana,espejo(e/2.2)).rgb;
  else if(capa==8){c=texture(hueso,espejo(vec2(e.x*.5+loc.x*.4,e.y)/1.5)).rgb;c=(vec3(.17)+vec3(dot(c,vec3(.26)))+c*.22)*vec3(1.20,1.12,.92)*(OUTPUT_IS_SRGB?.86:1.);}
  else c=texture(obsidiana,espejo(e/1.5+fase*7.)).rgb;
  float vena=smoothstep(.03,.22,min(c.g,c.b)-c.r*1.12);
  if(OUTPUT_IS_SRGB)c=c*1.15+.012;
  float luna=.66+.80*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
  vec3 l=luz_fria(c,world,CAMERA_POSITION_WORLD)*luna+c*.55;
  // La piedra pone su color: el fuego sólo la roza.
  if(capa>=4)l=mix(l,vec3(dot(l,vec3(.33)))*vec3(.86,1.,1.02),.6)*.7+c*.42;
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
