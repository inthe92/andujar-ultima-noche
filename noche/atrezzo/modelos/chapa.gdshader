shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D profile : source_color,filter_nearest,repeat_disable;
uniform sampler2D ends : source_color,filter_nearest,repeat_disable;
uniform int kind;
varying vec3 local;
void vertex(){local=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 ink=pow(COLOR.rgb,vec3(.4545));
 if(UV.x<1.){
  vec3 c=texture(ends,UV).rgb;
  if(!(c.r>.54 && c.b>.48 && c.g<.27))ink=c;
 }else if(UV.x<3.99){
  vec2 p=vec2(fract(UV.x),UV.y)*vec2(1536.,1024.);
  if(kind==4 && UV.x>=2.){
   // Match the front wheel arch to the bent chassis without shifting the doors.
   p.x-=smoothstep(148.,185.,p.y)*max(0.,1.-abs(p.x-941.)/76.)*62.;
  }
  if(UV.x>=3.){
   if(kind==1 && p.x>715. && p.x<886. && p.y>120. && p.y<161.)p.x=1601.-p.x;
   if(kind==3 && p.x>204. && p.x<307. && p.y>81. && p.y<135.)p.x=511.-p.x;
   if(kind==4 && p.x>631. && p.x<688. && p.y>141. && p.y<181.)p.x=1319.-p.x;
  }
  vec4 c=texture(profile,p/vec2(1536.,1024.));
  if(c.a>.48)ink=c.rgb;
 }else{
  vec3 cell=floor(local*90.);
  float grain=fract(sin(dot(cell,vec3(13.71,21.13,71.25)))*1378.);
  ink*=.88+.20*grain;
  if(grain<.012)ink*=.52;
  float edge=abs(local.z);
  float limit=kind==0?.64:(kind==1?.72:(kind==2?.79:.90));
  if(edge>limit-.036 && edge<limit-.017)ink*=.51;
  if(edge>limit-.017 && edge<limit)ink*=1.17;
  if(ink.b>ink.r*1.35 && ink.b>.4){
   ink+=vec3(.11,.35,.5)*step(.5,fract(cell.z*.23));
  }
 }
 vec3 base=ink*mix(.68,1.,smoothstep(.0,.68,local.y));
 if(noche_cine>.01) {
  // La carrocería deja de iluminarse como una textura a plena luz del día.
  vec3 pintura=luz(base,world,CAMERA_POSITION_WORLD,false);
  base=mix(base,pintura,.88*noche_cine);
 }
 ALBEDO=base;
}
