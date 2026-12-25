shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Balas, impactos, aro de aviso y manchas del suelo en un solo lote y sin
// mezclas: el borde se recorta a píxel, como el resto del arte.
uniform sampler2D atlas:source_color,filter_nearest_mipmap,repeat_disable;
varying flat float clase;
varying flat float fase;
varying flat float papel;
void vertex(){
 clase=floor(INSTANCE_CUSTOM.x*8.0+0.5);
 fase=INSTANCE_CUSTOM.y;
 papel=INSTANCE_CUSTOM.z;
}
void fragment(){
 vec3 tono=clase<0.5?vec3(1.0,0.36,0.04):(clase<1.5?vec3(0.55,0.10,1.0):(clase<2.5?vec3(0.10,0.55,1.0):vec3(1.0,0.05,0.03)));
 // Papeles: 0 bala, .25 impacto, .5 aro de aviso, 1 mancha en el suelo.
 float fila=papel<0.12?clase:(papel<0.37?5.0:4.0);
 float cuadro=clamp(floor(fase*4.0),0.0,3.0);
 // La ola de lava crece y mengua en vez de saltar de alta a baja.
 if(papel<0.12&&clase>2.5)cuadro=floor(3.99*(1.0-abs(fase*2.0-1.0)));
 vec4 tex=texture(atlas,(vec2(cuadro,fila)+UV)/vec2(4.0,6.0));
 if(papel>0.75){
  vec2 q=(floor(UV*18.0)+0.5)/18.0*2.0-1.0;
  float r=length(q);
  if(r>0.95||r<0.62)discard;
  ALBEDO=tono*0.55;
 }else{
  if(tex.a<0.5)discard;
  // Aro e impacto vienen en gris y toman el color de la bala.
  ALBEDO=papel<0.12?tex.rgb*1.45:mix(tono*(0.35+tex.r*2.0),vec3(1.7),smoothstep(0.72,1.0,tex.r)*0.75);
 }
}
