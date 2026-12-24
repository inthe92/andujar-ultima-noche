shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform float suavizado_borde=1.;
uniform sampler2D atlas:source_color,filter_nearest,repeat_disable;
uniform float filas=4.;
varying flat float etapa;
varying flat float celda;
varying flat float pulso;
varying flat float espejo;
void vertex(){
 etapa=floor(INSTANCE_CUSTOM.r*5.+.5);
 celda=etapa+6.*floor(INSTANCE_CUSTOM.a*3.+.5);
 vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 float x=VERTEX.x*(.75+.55*INSTANCE_CUSTOM.g);
 // Copa sana: brisa mínima en vértices superiores, base del árbol fija.
 if(etapa<.5)x+=.014*sin(TIME*1.16+MODEL_MATRIX[3].x*.71)*(1.-UV.y);
 VERTEX=right*x+vec3(0.,VERTEX.y,0.);
 espejo=INSTANCE_CUSTOM.b;
 pulso=etapa>0. && etapa<4.?1.+.11*sin(TIME*9.+MODEL_MATRIX[3].x*.67):1.;
}
void fragment(){
 vec2 uv=(vec2(mix(UV.x,1.-UV.x,espejo),UV.y)+vec2(mod(celda,3.),floor(celda/3.)))/vec2(3.,filas);
 vec2 px=1./vec2(textureSize(atlas,0));
 vec2 grid=vec2(3.,filas);
 vec2 offset=vec2(mod(celda,3.),floor(celda/3.));
 vec4 c=borde_sprite(atlas,uv,texture(atlas,uv),offset/grid+px*.5,(offset+1.)/grid-px*.5,suavizado_borde);
 if(c.a<.32)discard;
 ALBEDO=c.rgb*pulso;
}
