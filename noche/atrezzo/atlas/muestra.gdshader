shader_type canvas_item;
#include "res://noche/atrezzo/atlas/recorte.gdshaderinc"
uniform int mascara;
void fragment() {
 vec4 art=texture(TEXTURE,UV);
 if (recortar(art,mascara)) discard;
 COLOR=vec4(art.rgb,1.);
}
