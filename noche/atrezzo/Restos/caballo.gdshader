shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform bool tordo=false;
uniform sampler2D pelaje_artista:source_color,filter_linear_mipmap;
varying vec3 local;
varying float clase;
void vertex(){
 local=VERTEX;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 clase=UV2.x;
}
void fragment(){
 vec4 tex=texture(grano,local.xz*4.4+vec2(local.y*3.1,.19));
 vec4 fino=texture(grano,local.xz*19.+vec2(local.y*15.,.11));
 vec3 base=COLOR.rgb*(.76+.30*tex.r+.10*fino.g);
 if(clase>3.5){
  base=texture(pelaje_artista,UV).rgb;
  if(tordo){float gris=dot(base,vec3(.299,.587,.114));base=mix(vec3(gris*1.3),vec3(.52,.51,.49),smoothstep(.025,.25,gris)*.79);}
  base*=.88+.12*tex.r;
 }else if(clase<.5){
  float pelo=.94+.09*fino.g;
  base*=pelo;
  if(tordo){
   float parches=texture(grano,local.xz*1.83+vec2(local.y*2.27,.52)).r;
   base*=.66+.48*smoothstep(.22,.7,parches);
  }
  base*=mix(.72,1.,smoothstep(.02,.40,local.y));
 }else if(clase<1.5){
  base*=.78+.22*sin(UV.y*19.+fino.r*4.);
 }else if(clase>2.5){
  vec2 uv=UV;
  float borde=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
  vec2 patron=abs(fract(uv*vec2(6.,7.))-.5);
  float diam=1.-smoothstep(.035,.065,abs(patron.x+patron.y-.24));
  float centro=1.-smoothstep(.045,.085,length(patron));
  float bordado=max(diam*.73,centro);
  float ribete=1.-smoothstep(.037,.045,borde);
  float interior=(1.-smoothstep(.068,.076,borde))*smoothstep(.051,.059,borde);
  base=mix(base,vec3(.48,.32,.11)*(.78+.36*tex.r),max(ribete,max(interior,bordado*.8)));
  base*=.86+.14*fino.r;
 }
 ALBEDO=base;
 ROUGHNESS=clase>2.5?.92:.82;
 SPECULAR=.26;
 // El mapa nocturno mantiene los pelajes visibles bajo las farolas, junto
 // al sombreado nativo y la nueva oclusión ambiental, sin aspecto plástico.
 EMISSION=max(luz(base,world,CAMERA_POSITION_WORLD,false)*.90,base*vec3(.18,.21,.25));
}
