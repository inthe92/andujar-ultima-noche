shader_type spatial;
render_mode unshaded,cull_disabled;
// Dos capas del grano de la ciudad que se cruzan despacio: costra negra y vetas.
uniform sampler2D grano : filter_nearest_mipmap,repeat_enable;
uniform bool piedra=false;
uniform float nivel=-9.;
uniform float alcance=156.; // plano lejano de la cámara
uniform vec3 horizonte : source_color = vec3(.20,.045,.030);
varying vec3 mundo;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){mundo=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float lejos=distance(CAMERA_POSITION_WORLD,mundo);
 vec3 c;
 if(piedra){
  vec2 m=floor(vec2(mundo.x+mundo.y*.5,mundo.z+mundo.y*1.3)*5.)/5.;
  float g=nube(m*.35)*.5+nube(m*1.3)*.3+texture(grano,m*.21).r*.4;
  c=mix(vec3(.085,.060,.062),vec3(.30,.205,.18),g*g);
  // Grietas encendidas y el resplandor de la lava al pie del acantilado.
  float grieta=1.-smoothstep(.0,.035,abs(nube(m*.16+7.)-.5));
  c+=vec3(1.,.27,.04)*grieta*(.45+.25*sin(TIME*1.1+m.x*.3));
  float pie=1.-smoothstep(nivel,-.5,mundo.y);
  c+=vec3(1.,.28,.05)*pie*(.12+.5*g);
 }else{
  vec2 m=floor(mundo.xz*2.)/2.;
  vec2 q=m*.055+vec2(TIME*.020,-TIME*.013);
  float a=nube(q)*.62+nube(q*2.7+vec2(4.,TIME*.03))*.38;
  float b=nube(m*.021+vec2(-TIME*.006,3.)+a*.55);
  float veta=1.-smoothstep(.0,.085,abs(a-.5));
  float calor=clamp(veta*.9+smoothstep(.50,.86,b)*.8,0.,1.);
  c=mix(vec3(.13,.022,.014),vec3(.92,.20,.025),smoothstep(.08,.75,calor));
  c=mix(c,vec3(1.,.70,.20),smoothstep(.70,1.,calor)*(.75+.25*sin(TIME*1.3+a*20.)));
  c*=.68+.12*azar(m);
 }
 // Se funde con el horizonte del cielo antes del plano lejano.
 ALBEDO=mix(c,horizonte,smoothstep(.55,.98,lejos/alcance));
}
