shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://noche/atrezzo/atlas/recorte.gdshaderinc"
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform int mascara;
uniform bool girar;
void vertex() {
 if (girar) {
  vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
  vec3 p=MODEL_MATRIX[3].xyz+right*VERTEX.x*length(MODEL_MATRIX[0].xyz);
  p.y+=VERTEX.y*length(MODEL_MATRIX[1].xyz);
  POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
 } else {
  POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 }
}
void fragment() {
 vec4 art=texture(atlas, UV);
 if (recortar(art, mascara)) discard;
 ALBEDO=art.rgb;
}
