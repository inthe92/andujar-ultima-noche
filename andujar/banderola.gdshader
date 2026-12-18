shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_disable;
void fragment() {
 vec2 uv=UV;
 if (!FRONT_FACING) uv.x = (floor(uv.x*4.)+.5)*.5-uv.x;
 ALBEDO=texture(sheet,uv).rgb;
}
