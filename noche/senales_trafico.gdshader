shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform sampler2D placa:filter_nearest,repeat_disable;
uniform bool es_placa=false;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 viejo=texture(grano,world.xz*4.1+vec2(world.y*3.7,.45));
 vec4 fino=texture(grano,UV*9.5+vec2(world.x*.1,world.z*.1));
 vec3 base=COLOR.rgb;
 float suciedad=smoothstep(.35,.76,viejo.r)*smoothstep(.2,.8,fino.g);
 if(es_placa){
  base*=texture(placa,UV).rgb;
  base*=.79+.24*viejo.g+.11*fino.r;
  base=mix(base,vec3(.22,.15,.11),suciedad*.32);
  // Reflejo de pintura moderado, legible al aproximarse, no autoiluminado.
  float cerca=1.-smoothstep(3.,16.,distance(CAMERA_POSITION_WORLD,world));
  ALBEDO=luz(base,world,CAMERA_POSITION_WORLD,false)+base*.12*cerca;
 }else{
  base*=.70+.29*viejo.g+.12*fino.r;
  base=mix(base,vec3(.27,.12,.045),suciedad*.30);
  ALBEDO=luz(base,world,CAMERA_POSITION_WORLD,false);
 }
}
