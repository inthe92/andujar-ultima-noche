shader_type canvas_item;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform float suavizado_borde=1.;
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 // El sampler TEXTURE es builtin de CanvasItem: no pasarlo como argumento.
 float blanco=borde_blanco(c);
 if(suavizado_borde>0. && c.a>.01 && blanco>=.025){
  vec2 px=TEXTURE_PIXEL_SIZE;
  vec2 lo=px*.5;vec2 hi=vec2(1.)-lo;
  vec4 a=texture(TEXTURE,clamp(UV+vec2(px.x,0.),lo,hi));
  vec4 b=texture(TEXTURE,clamp(UV-vec2(px.x,0.),lo,hi));
  vec4 d=texture(TEXTURE,clamp(UV+vec2(0.,px.y),lo,hi));
  vec4 e=texture(TEXTURE,clamp(UV-vec2(0.,px.y),lo,hi));
  c=borde_mezcla(c,a,b,d,e,blanco,suavizado_borde);
 }
 COLOR=c;
}
