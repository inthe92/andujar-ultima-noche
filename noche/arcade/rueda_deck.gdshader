shader_type canvas_item;
render_mode unshaded;
uniform sampler2D escena : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
 COLOR=vec4(textureLod(escena,SCREEN_UV,2.4).rgb*vec3(0.58,0.52,0.50),1.0);
}
