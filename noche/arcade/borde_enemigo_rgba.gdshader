shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_prepass_alpha;
#include "res://noche/arcade/marcha.gdshaderinc"
uniform sampler2D skin:source_color,filter_linear,repeat_disable;
uniform float cutoff=.02;
uniform bool billboard=true;
uniform float suavizado_borde=0.;
uniform vec4 region=vec4(0.,0.,1.,1.);
void vertex(){
 vec3 x=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 vec3 z=normalize(cross(x,vec3(0.,1.,0.)));
 if(billboard) MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(x,0.),vec4(0.,1.,0.,0.),vec4(z,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 uv=articular(UV,region,vec2(textureSize(skin,0)));
 if(fuera_recorte(uv,region))discard;
 vec4 c=texture(skin,uv);
 if(c.a<cutoff)discard;
 ALBEDO=c.rgb*COLOR.rgb;
 // Humo y fuego conservan su alfa original: antes el recorte a 0,4 los
 // convertía en formas opacas claras incluso con un PNG transparente.
 ALPHA=c.a*COLOR.a;
}
