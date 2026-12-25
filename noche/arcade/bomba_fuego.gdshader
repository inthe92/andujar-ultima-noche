shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// 0 columna que señala la bomba, 1 estela de la subida y la caída, 2 frente de fuego.
uniform int tipo=0;
uniform float fuerza=1.;
uniform float vuelta=1.;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void fragment(){
 float bajo=clamp(UV.y*2.,0.,1.); // 0 arriba, 1 en la base
 if(tipo==0){
  float raya=step(.60,azar(vec2(floor(UV.x*26.),floor(bajo*70.+TIME*22.)/9.)));
  float cerca=smoothstep(6.,22.,distance(CAMERA_POSITION_WORLD,NODE_POSITION_WORLD));
  ALBEDO=mix(vec3(1.,.10,.03),vec3(1.,.55,.16),raya)*(.30+.45*raya)*(.25+.75*bajo)*smoothstep(0.,.12,bajo)*mix(.40,1.,cerca);
 }else if(tipo==1){
  vec2 m=floor(vec2(UV.x*30.,bajo*90.+TIME*60.));
  float f=nube(vec2(m.x*.5,m.y*.16))*.7+azar(m)*.3;
  ALBEDO=mix(vec3(1.,.20,.02),vec3(1.,.82,.36),step(.62,f))*smoothstep(.34,.62,f)*.85;
 }else{
  float giro=UV.x*max(6.28*vuelta,30.);
  vec2 m=floor(vec2(giro*3.,bajo*36.))/vec2(3.,36.);
  float lengua=nube(vec2(m.x*.55,TIME*5.))*.6+nube(vec2(m.x*1.9,TIME*9.))*.4;
  float altura=1.-m.y; // de 0 en el suelo a 1 arriba
  float f=step(altura,.22+.78*lengua);
  vec3 c=mix(vec3(1.,.86,.46),vec3(1.,.24,.03),smoothstep(.0,.62,altura/(.25+lengua)));
  ALBEDO=c*f*(1.-altura*.55)*fuerza;
 }
}
