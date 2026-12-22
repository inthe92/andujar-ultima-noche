shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform int tipo=0;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float azar(vec2 p){return fract(sin(dot(p,vec2(23.37,117.15)))*4583.31);}
void fragment(){
 vec2 p=world.xz;
 vec4 piedra=texture(grano,p*3.1+vec2(.4,.13));
 vec4 fino=texture(grano,p*15.+vec2(.63,.21));
 vec3 base=COLOR.rgb;
 if(tipo==0){
  // Tierra oscura y compactada, con grava minúscula y humedad irregular.
  base*=.43+.4*piedra.r+.24*fino.g;
  float mote=step(.88,azar(floor(p*46.)));
  base=mix(base,vec3(.30,.26,.18)*(.6+.4*fino.r),mote*.22);
  base=mix(base,base*.57,smoothstep(.43,.75,piedra.b)*.67);
  float borde=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
  base*=mix(.55,1.,smoothstep(.0,.13,borde));
  float r=length(UV-.5);
  base*=mix(.66,1.,smoothstep(.11,.35,r));
 }else if(tipo==1){
  float surco=smoothstep(.019,.065,min(fract(UV.x*3.),1.-fract(UV.x*3.)));
  float filo=smoothstep(.02,.09,min(UV.y,1.-UV.y));
  base*=mix(.52,1.,surco)*mix(.77,1.,filo)*(.76+.3*piedra.r+.14*fino.g);
 }else{
  // Tonos de hojarasca seca, sin transparencia ni sprites verticales.
  base*=.72+.35*fino.r;
  base*=mix(.59,1.,smoothstep(.0,.07,abs(UV.x-.5)));
 }
 vec3 noct=luz(base,world,CAMERA_POSITION_WORLD,true);
 // Tierra húmeda visible en el ambiente frío; no elevar luz general
 // ni convertir el alcorque en una superficie luminosa.
 if(tipo==0){
  float cerca=1.-smoothstep(1.0,12.,length(CAMERA_POSITION_WORLD-world));
  noct+=vec3(.22,.112,.040)*(.38+.62*cerca)*(.55+.45*fino.r);
 }else if(tipo==1)noct+=base*.058;
 else noct+=vec3(.18,.10,.032)*(.65+.35*fino.r);
 ALBEDO=noct;
}
