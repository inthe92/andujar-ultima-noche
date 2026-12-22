shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform sampler2D atlas:source_color,filter_linear_mipmap,repeat_disable;
// 0 piedra, 1 forja, 2 carpintería/terracota, 3 vegetación
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 v=normalize(CAMERA_POSITION_WORLD-world);
 vec2 m=abs(n.y)>.7?world.xz:vec2(dot(world,normalize(cross(vec3(0.,1.,0.),n))),world.y);
 float gr=texture(grano,m*3.1).r;
 float wear=texture(grano,m*.51).b;
 vec3 c=COLOR.rgb;
 int clase=int(round((1.-COLOR.a)*3.));
 if(clase==0){
  vec2 q=abs(fract(m*.72+vec2(.12,.45))*2.-1.);
  vec3 stone=texture(atlas,(vec2(118.,360.)+q*vec2(20.,61.))/vec2(1536.,1024.)).rgb;
  float pig=clamp(dot(stone,vec3(.30,.59,.11))/.39,.55,1.35);
  c*=mix(1.,pig,.42)*(.78+.20*gr+.12*wear);
 }else if(clase==1){
  float rust=smoothstep(.57,.78,.62*wear+.38*gr);
  c=mix(c,vec3(.29,.12,.045),rust*.55)*(.81+.22*gr);
 }else if(clase==2){
  float veta=texture(grano,m*vec2(.67,7.2)).g;
  c*=.81+.22*veta+.08*gr;
 }else c*=.77+.34*gr;
 float profile=.64+.36*abs(dot(n,normalize(vec3(.48,.42,.76))));
 float rim=pow(1.-abs(dot(n,v)),2.9);
 vec3 light=luz(c,world,CAMERA_POSITION_WORLD,false)*profile;
 if(clase==1)light+=vec3(.22,.28,.36)*rim*.035;
 ALBEDO=max(light,c*vec3(.095,.12,.15))*profile;
}
