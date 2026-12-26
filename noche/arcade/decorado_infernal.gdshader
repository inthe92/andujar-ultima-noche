shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,skip_vertex_transform;
// Piras, llamas y ajusticiados del Arcade en un único lote. Cada figura gira
// sobre su eje vertical para mirar a la cámara.
// INSTANCE_CUSTOM: hoja (0 pila, 1 llama, 2 ajusticiado), celda (+100 = espejo), fase, metros hacia la cámara.
// COLOR.r: desplazamiento lateral; COLOR.g: 1 si cuelga y se balancea.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D pilas:source_color,filter_nearest_mipmap,repeat_disable;
uniform sampler2D llamas:source_color,filter_nearest_mipmap,repeat_disable;
uniform sampler2D figuras:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec4 con_volumen[6]; // piras que ya arden con volumen: ahí no se dibuja la llama
varying flat vec4 dato;
varying flat float apagada;
varying flat float ancla;
void vertex(){
 dato=INSTANCE_CUSTOM;
 vec3 eje=MODEL_MATRIX[3].xyz;
 vec2 d=CAMERA_POSITION_WORLD.xz-eje.xz;
 float lejos=max(length(d),.001);
 d/=lejos;
 vec3 derecha=vec3(d.y,0.,-d.x);
 float ancho=length(MODEL_MATRIX[0].xyz);
 float alto=length(MODEL_MATRIX[1].xyz);
 float bajo=UV.y;
 float vaiven=COLOR.g*bajo*alto*.035*sin(TIME*.85+dato.z*6.283);
 ancla=eje.y;apagada=0.;
 if(dato.x>.5&&dato.x<1.5)for(int i=0;i<6;i++)if(con_volumen[i].w>.5&&distance(con_volumen[i].xz,eje.xz)<.6&&abs(con_volumen[i].y-eje.y)<2.)apagada=1.;
 if(apagada>.5)world=eje;
 world=eje+derecha*((UV.x-.5)*ancho+COLOR.r+vaiven)+vec3(0.,(1.-UV.y)*alto,0.)+vec3(d.x,0.,d.y)*min(dato.w,lejos*.4);
 VERTEX=(VIEW_MATRIX*vec4(world,1.)).xyz;
 NORMAL=normalize((VIEW_MATRIX*vec4(d.x,0.,d.y,0.)).xyz);
}
vec2 casilla(vec2 uv,float celda,vec2 malla){
 return (uv+vec2(mod(celda,malla.x),floor(celda/malla.x)))/malla;
}
void fragment(){
 vec2 uv=UV;
 float celda=dato.y;
 if(celda>99.5){celda-=100.;uv.x=1.-uv.x;}
 vec4 c;
 if(dato.x<.5){
  c=texture(pilas,casilla(uv,celda,vec2(3.,3.)));
  if(c.a<.4)discard;
  // El fuego está pegado: lo baña desde abajo y aviva las brasas del dibujo.
  float pulso=.86+.14*sin(TIME*11.+dato.z*6.283)*sin(TIME*6.3+dato.z*17.);
  float brasa=smoothstep(.10,.42,c.r-c.b)*step(c.b,.30);
  vec3 base=luz(c.rgb,world,CAMERA_POSITION_WORLD,false);
  ALBEDO=base*.6+c.rgb*vec3(1.05,.66,.42)*pulso*mix(1.15,.62,1.-UV.y)+c.rgb*vec3(1.35,.75,.35)*brasa*pulso;
 }else if(dato.x<1.5){
  float cuadro=mod(floor(TIME*13.+dato.z*12.),12.);
  c=texture(llamas,casilla(uv,cuadro,vec2(4.,3.)));
  if(c.a<.4)discard;
  ALBEDO=c.rgb*1.12;
 }else{
  c=texture(figuras,casilla(uv,celda,vec2(4.,2.)));
  if(c.a<.4)discard;
  ALBEDO=luz(c.rgb,world,CAMERA_POSITION_WORLD,false)*1.15+c.rgb*vec3(.20,.13,.11);
 }
}
