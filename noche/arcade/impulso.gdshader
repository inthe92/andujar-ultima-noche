shader_type spatial;
render_mode unshaded,cull_disabled;
// Lámina de dos discos: izquierda (naranja), impulso libre; derecha (azul), subida al tejado.
// Alfa 0 recorta, .5 es chapa y 1 es hueco encendido.
uniform sampler2D hoja : source_color,filter_nearest_mipmap;
uniform bool sube=false;
uniform bool canto=false;
void fragment(){
 float lado=sube?.5:0.;
 float pulso=.62+.38*sin(TIME*(sube?7.:4.5));
 if(canto){
  // El borde repite la corona de la chapa, no un gris liso.
  float a=UV.x*6.28318*1.;
  vec2 q=vec2(cos(a),sin(a))*(.44+.045*UV.y)+.5;
  vec4 t=texture(hoja,vec2(q.x*.5+lado,q.y));
  float ranura=step(.18,fract(UV.x*16.));
  ALBEDO=t.rgb*mix(.30,.62,ranura)*(1.-UV.y*.8);
 }else{
  vec4 t=texture(hoja,vec2(UV.x*.5+lado,UV.y));
  if(t.a<.25)discard;
  float r=length(UV*2.-1.);
  float onda=1.-smoothstep(.0,.22,abs(r-fract(TIME*(sube?1.1:.55))));
  ALBEDO=t.a>.75?t.rgb*(.75+.75*pulso+onda*.9):t.rgb;
 }
}
