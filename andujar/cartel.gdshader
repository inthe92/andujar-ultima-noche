shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_disable;
#include "res://noche/luz.gdshaderinc"

// Each quad is modelled on X/Y. UV2.x is its signed distance from the pivot.
// The Y axis is fixed, so the bottom edge always rests on the same ground point.
void vertex() {
 vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
 VERTEX += (right - vec3(1.,0.,0.)) * UV2.x;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
 vec4 sample_color = texture(sheet, UV);
 if (sample_color.a < .50) discard;
 ALBEDO = luz(sample_color.rgb*COLOR.rgb,world,CAMERA_POSITION_WORLD,false);
}
