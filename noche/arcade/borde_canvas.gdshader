shader_type canvas_item;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform float suavizado_borde=1.;
// La luz del sitio, puesta por luz_arma.gd: la de alrededor y la que viene de un lado.
uniform vec3 luz_base=vec3(1.);
uniform vec3 luz_lado=vec3(0.);
uniform vec2 luz_de=vec2(0.,-1.);
float claro(vec4 c){return dot(c.rgb,vec3(.30,.55,.15))*c.a;}
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 // El sampler TEXTURE es builtin de CanvasItem: no pasarlo como argumento.
 float blanco=borde_blanco(c);
 vec2 px=TEXTURE_PIXEL_SIZE;
 vec2 lo=px*.5;vec2 hi=vec2(1.)-lo;
 if(suavizado_borde>0. && c.a>.01 && blanco>=.025){
  vec4 a=texture(TEXTURE,clamp(UV+vec2(px.x,0.),lo,hi));
  vec4 b=texture(TEXTURE,clamp(UV-vec2(px.x,0.),lo,hi));
  vec4 d=texture(TEXTURE,clamp(UV+vec2(0.,px.y),lo,hi));
  vec4 e=texture(TEXTURE,clamp(UV-vec2(0.,px.y),lo,hi));
  c=borde_mezcla(c,a,b,d,e,blanco,suavizado_borde);
 }
 if(c.a>.01){
  // El relieve se saca del propio dibujo: lo claro sobresale.
  vec2 q=px*2.;
  vec4 t=texture(TEXTURE,clamp(UV+luz_de*q,lo,hi));vec4 s=texture(TEXTURE,clamp(UV-luz_de*q,lo,hi));
  float cara=clamp(.52+(claro(s)-claro(t))*1.5+dot(SCREEN_UV-vec2(.55,.82),luz_de)*.9,.10,1.35);
  float canto=1.-texture(TEXTURE,clamp(UV+luz_de*px*5.,lo,hi)).a*step(lo.x,UV.x+luz_de.x*px.x*5.);
  vec3 luz=luz_base+luz_lado*cara;
  // Lo que ya arde en el dibujo, el fogonazo o una brasa, no se apaga.
  float fuego=smoothstep(.62,.95,c.r)*smoothstep(.10,.42,c.r-c.b);
  c.rgb=c.rgb*mix(luz,max(luz,vec3(1.)),fuego)+luz_lado*canto*(.10+.50*claro(c));
 }
 COLOR=c;
}
