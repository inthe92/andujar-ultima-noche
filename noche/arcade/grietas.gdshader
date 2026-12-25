shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// Raja en el suelo: borde quemado, paredes de roca y lava al fondo. UV.x corre a lo
// largo y UV.y es la distancia al centro, las dos en metros.
uniform float largo=6.;
uniform float semilla=0.;
uniform float boca=0.;
uniform float marca=0.;
uniform float fria=0.;
varying vec3 mundo;
varying vec3 lado;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){mundo=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;lado=(MODEL_MATRIX*vec4(TANGENT,0.)).xyz;}
// Lo que falta hasta el borde de la raja: negativo, dentro.
float borde(vec2 q,float abre){
 float punta=smoothstep(0.,1.5,q.x)*smoothstep(0.,1.5,largo-q.x);
 float eje=(nube(vec2(q.x*1.5,semilla))-.5)*.34+(nube(vec2(q.x*5.3,semilla+9.))-.5)*.13;
 float medio=(.045+.035*marca+.39*abre)*punta*(.72+.5*nube(vec2(q.x*2.3,semilla+4.)));
 return abs(q.y-eje)-medio+(1.-punta)*.10;
}
void fragment(){
 // Píxel gordo, como el resto de la ciudad.
 vec2 q=floor(UV*26.)/26.;
 float abre=boca;
 float d=borde(q,abre);
 vec3 v=normalize(CAMERA_POSITION_WORLD-mundo);
 float ladea=dot(v,normalize(lado))/max(v.y,.30);
 float hondo=.17*abre;
 // Se mira el fondo desde donde estás: la pared del lado de acá tapa la lava.
 float fondo=borde(vec2(q.x,q.y-ladea*hondo),abre);
 vec2 m=floor(mundo.xz*22.)/22.;
 float a=nube(m*2.1+vec2(TIME*.22,-TIME*.13)+semilla)*.6+nube(m*5.2+vec2(-TIME*.31,TIME*.17))*.4;
 float veta=1.-smoothstep(.0,.13,abs(a-.5));
 vec3 lava=mix(vec3(.78,.11,.012),vec3(1.,.40,.05),smoothstep(.25,.7,a));
 lava=mix(lava,vec3(1.,.80,.28),veta*(.75+.25*sin(TIME*2.1+a*18.)));
 vec3 roca=mix(vec3(.10,.03,.02),vec3(.80,.20,.04),clamp(1.-fondo*6.,0.,1.)*.9)*(.75+.5*azar(m));
 float late=.78+.22*sin(TIME*11.);
 vec3 c;float t;
 if(d<0.){
  c=mix(roca,lava,step(fondo,0.)*step(.02,abre));
  // Antes de abrirse sólo asoma el rescoldo por la rendija.
  c=mix(mix(vec3(.75,.16,.03),vec3(1.,.66,.18),marca)*late,c,smoothstep(0.,.25,abre));
  t=1.;
 }else{
  // Costra negra, ramales finos y el resplandor alrededor.
  float quemado=1.-smoothstep(.0,.03+.13*abre*nube(m*4.)+.05*abre,d);
  float ramal=(1.-smoothstep(.0,.045,abs(nube(m*1.9+semilla)-.5)))*(1.-smoothstep(.05,.55,d));
  float halo=pow(max(0.,1.-d/.72),2.2)*(.42*abre+(.18+.34*marca)*late*(1.-abre));
  c=vec3(1.,.30,.05)*(halo*1.5+ramal*(.25*marca+.75*abre));
  c=mix(c,vec3(.035,.02,.02)+vec3(1.,.28,.04)*halo*.55,quemado);
  t=max(quemado*.92,max(halo,ramal*.85*max(marca*.6,abre)));
  t*=smoothstep(1.12,.8,abs(UV.y));
 }
 // Al enfriarse queda la costra y luego nada.
 c=mix(c,vec3(.04,.03,.032),fria);
 // La imagen nativa aclara los naranjas: aquí se bajan para que siga siendo lava.
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 c*=vec3(1.,.58,.40);
#endif
 ALBEDO=c;ALPHA=clamp(t,0.,1.)*smoothstep(0.,.25,marca)*(1.-smoothstep(.55,1.,fria));
}
