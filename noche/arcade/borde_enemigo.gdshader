shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
#include "res://noche/arcade/marcha.gdshaderinc"
uniform sampler2D skin:source_color,filter_nearest,repeat_disable;
uniform float cutoff=.4;
uniform bool billboard=true;
uniform float suavizado_borde=1.;
uniform vec4 region=vec4(0.,0.,1.,1.);
instance uniform float azul=0.; // élite: lo que era brasa arde en azul
void vertex(){
 // Billboard fijo Y, equivalente al Sprite3D original: conserva giro y altura.
 vec3 x=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 vec3 z=normalize(cross(x,vec3(0.,1.,0.)));
 if(billboard) MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(x,0.),vec4(0.,1.,0.,0.),vec4(z,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 px=1./vec2(textureSize(skin,0));
 vec2 uv=articular(UV,region,vec2(textureSize(skin,0)));
 if(fuera_recorte(uv,region))discard;
 vec4 c=texture(skin,uv);
 c=borde_sprite(skin,uv,c,region.xy+px*.5,region.xy+region.zw-px*.5,suavizado_borde);
 if(c.a<cutoff)discard;
 // El gris de la piel se oscurece; sólo cambia de color lo que tiene color.
 if(azul>0.){float viva=smoothstep(.03,.20,c.r-c.b*1.25);c.rgb=mix(c.rgb*vec3(.62,.74,1.02),vec3(c.b+c.g*.55,c.r*.45+c.g*.95,c.r*1.45+.04),viva);}
 ALBEDO=c.rgb*COLOR.rgb;
}
