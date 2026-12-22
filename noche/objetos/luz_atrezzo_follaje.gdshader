shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,depth_prepass_alpha;
#include "res://noche/objetos/luz_atrezzo_3d.gdshaderinc"
void fragment(){
 vec4 ink=texture(atlas,UV)*tinta;
 ALPHA=ink.a;
 ALPHA_SCISSOR_THRESHOLD=recorte;
 ALBEDO=ink.rgb;
 EMISSION=rebote_atrezzo(ink.rgb,CAMERA_POSITION_WORLD);
 ROUGHNESS=rugosidad;
 METALLIC=0.;
 SPECULAR=.13;
}
