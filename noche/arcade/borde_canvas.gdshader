shader_type canvas_item;
#include "res://noche/arcade/borde_sprite.gdshaderinc"
uniform float suavizado_borde=1.;
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 COLOR=borde_sprite(TEXTURE,UV,c,TEXTURE_PIXEL_SIZE*.5,vec2(1.)-TEXTURE_PIXEL_SIZE*.5,suavizado_borde);
}
