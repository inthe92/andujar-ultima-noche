shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
uniform sampler2D atlas:source_color,filter_nearest,repeat_disable;
uniform sampler2D cenizas:source_color,filter_nearest,repeat_disable;
// Tono equivalente a .72 sRGB en ambos renderizadores. Sólo copa sana:
// el incendio, las brasas y las poses de ceniza conservan su propio arte.
uniform float tono_sano:hint_range(0.0,1.0)=.72;
varying flat float etapa;
varying flat float especie;
varying flat float pulso;
varying flat float espejo;
void vertex(){
 etapa=floor(INSTANCE_CUSTOM.r*5.+.5);
 especie=floor(INSTANCE_CUSTOM.a*3.+.5);
 vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 float x=VERTEX.x*(.75+.55*INSTANCE_CUSTOM.g);
 // Copa sana: brisa mínima en vértices superiores, base del árbol fija.
 if(etapa<.5)x+=.014*sin(TIME*1.16+MODEL_MATRIX[3].x*.71)*(1.-UV.y);
 VERTEX=right*x+vec3(0.,VERTEX.y,0.);
 espejo=INSTANCE_CUSTOM.b;
 // Tres estados del reloj, una única pose de fuego real.
 pulso=etapa>0. && etapa<4.?1.+.10*sin(TIME*9.+MODEL_MATRIX[3].x*.67):1.;
}
void fragment(){
 vec4 c;
 vec2 local=vec2(mix(UV.x,1.-UV.x,espejo),UV.y);
 if(etapa<4.){
  vec2 uv=(local+vec2(especie,etapa>.5?1.:0.))/vec2(4.,2.);
  c=texture(atlas,uv);
 }else{
  // Igual punto de anclaje y escala física en el atlas de cenizas.
  // Celdas 352x480, referencia 320px, suelo 472px.
  vec2 coord=vec2((local.x-.5)*480./448.*320.+176.,472.-(632.-local.y*640.)/448.*320.);
  if(coord.x<.5 || coord.x>351.5 || coord.y<.5 || coord.y>479.5)discard;
  vec2 uv=(coord/vec2(352.,480.)+vec2(especie,etapa>4.5?1.:0.))/vec2(4.,2.);
  c=texture(cenizas,uv);
 }
 if(c.a<.32)discard;
 float sano=OUTPUT_IS_SRGB?tono_sano:pow(tono_sano,2.2);
 ALBEDO=c.rgb*pulso*(etapa<.5?sano:1.);
}
