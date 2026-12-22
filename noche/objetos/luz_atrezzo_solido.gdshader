shader_type spatial;
render_mode cull_disabled,ambient_light_disabled;
#include "res://noche/objetos/luz_atrezzo_3d.gdshaderinc"
void fragment(){
 vec4 ink=texture(atlas,UV)*tinta;
 ALBEDO=ink.rgb;
 EMISSION=rebote_atrezzo(ink.rgb,CAMERA_POSITION_WORLD);
 ROUGHNESS=rugosidad;
 METALLIC=metal;
 SPECULAR=.26;
}
