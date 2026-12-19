shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D livery:source_color,filter_nearest,repeat_disable;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 pixel;
 if(UV.x<0.5){
  pixel=vec2(128.+40.*p.x,44.-40.*p.y);
  // Mantener el rótulo legible al mirar desde el costado opuesto.
  if(p.z<0. && pixel.x>51. && pixel.x<207. && pixel.y>=42. && pixel.y<59.)pixel.x=258.-pixel.x;
  pixel.y=clamp(pixel.y,0.,87.);
 }else{
  float u=clamp((p.x+8.3)/6.5,0.,1.);
  pixel=vec2(u*252.,108.-17.*(p.y-mix(1.04,.26,u))/mix(.14,.56,u));
  pixel.y=clamp(pixel.y,88.,127.);
 }
 vec3 ink=texture(livery,(floor(pixel)+.5)/vec2(256.,128.)).rgb;
 ALBEDO=ink*UV.y;
}
