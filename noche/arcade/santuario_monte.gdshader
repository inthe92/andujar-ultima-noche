shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,skip_vertex_transform;
// Encinas, matas y carretas en un lote; cada una gira sobre su eje hacia la cámara.
// INSTANCE_CUSTOM: hoja (0 monte, 1 carretas), celda (+100 = espejo), fase, vaivén.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D monte:source_color,filter_nearest_mipmap,repeat_disable;
uniform sampler2D objetos:source_color,filter_nearest_mipmap,repeat_disable;
uniform sampler2D carretas:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec3 tibio=vec3(1.); // corrige el azul de la noche donde manda la lava
varying flat vec4 dato;
void vertex(){
 dato=INSTANCE_CUSTOM;
 vec3 eje=MODEL_MATRIX[3].xyz;
 vec2 d=CAMERA_POSITION_WORLD.xz-eje.xz;
 d/=max(length(d),.001);
 float alto=length(MODEL_MATRIX[1].xyz);
 float copa=(1.-UV.y)*(1.-UV.y);
 float viento=dato.w*copa*alto*.018*sin(TIME*.9+dato.z*6.283);
 world=eje+vec3(d.y,0.,-d.x)*((UV.x-.5)*length(MODEL_MATRIX[0].xyz)+viento)+vec3(0.,(1.-UV.y)*alto,0.);
 VERTEX=(VIEW_MATRIX*vec4(world,1.)).xyz;
 NORMAL=normalize((VIEW_MATRIX*vec4(d.x,0.,d.y,0.)).xyz);
}
void fragment(){
 vec2 uv=UV;float celda=dato.y;
 if(celda>99.5){celda-=100.;uv.x=1.-uv.x;}
 vec4 c;
 if(dato.x<.5)c=texture(monte,(uv+vec2(mod(celda,4.),floor(celda/4.)))/vec2(4.,2.));
 else{
  uv=(uv+vec2(mod(celda,3.),floor(celda/3.)))/vec2(3.,2.);
  c=dato.x<1.5?texture(carretas,uv):texture(objetos,uv);
  if(dato.x>1.5)c.rgb*=vec3(1.3,1.02,.74); // la noche del Arcade enfría la madera
 }
 if(c.a<.45)discard;
 vec3 seco=c.rgb*tibio;
 // El fuego dibujado arde de verdad; las brasas laten.
 float brasa=smoothstep(.22,.55,c.r-c.b*1.15)*smoothstep(.45,.75,c.r)*step(c.b,.62);
 float pulso=.88+.12*sin(TIME*10.+dato.z*6.283+world.y*2.);
 vec3 l=luz(seco,world,CAMERA_POSITION_WORLD,false)*1.22+seco*vec3(.15,.09,.07);
 bool arde=dato.x<.5?(celda>3.5&&celda<5.5):(dato.x>1.5||celda>2.5);
 ALBEDO=arde?mix(l,c.rgb*1.15*pulso,brasa):l;
}
