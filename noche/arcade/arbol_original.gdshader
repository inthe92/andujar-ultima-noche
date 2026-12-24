shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform sampler2D atlas:source_color,filter_nearest,repeat_disable;
varying flat float especie;
void vertex(){
 especie=INSTANCE_CUSTOM.r;
 // Mismas regiones y desplazamientos horizontales de Almez.tscn
 // y Jacaranda.tscn, en coordenadas unitarias de su quad.
 float desplazamiento=mix(39./528.,12./472.,especie);
 vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 float x=VERTEX.x+desplazamiento;
 x+=.008*sin(TIME*1.16+MODEL_MATRIX[3].x*.71)*(1.-UV.y);
 VERTEX=right*x+vec3(0.,VERTEX.y,0.);
}
void fragment(){
 vec2 o=mix(vec2(1004.,480.),vec2(519.,479.),especie);
 vec2 s=mix(vec2(528.,520.),vec2(472.,523.),especie);
 vec2 dims=vec2(textureSize(atlas,0));
 vec2 uv=(o+UV*s)/dims;
 vec4 c=borde_sprite(atlas,uv,texture(atlas,uv),(o+.5)/dims,(o+s-.5)/dims,1.);
 if(c.a<.42)discard;
 ALBEDO=c.rgb;
}
