shader_type canvas_item;
render_mode unshaded;
uniform sampler2D escena : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float desenfoque : hint_range(1.0, 6.0) = 3.6;

void fragment() {
 float lod = clamp(desenfoque + log2(1.0 / (720.0 * SCREEN_PIXEL_SIZE.y)), 1.0, 6.0);
 vec3 fondo = textureLod(escena, SCREEN_UV, lod).rgb;
 vec2 p = SCREEN_UV - vec2(0.5);
 float borde = smoothstep(0.02, 0.48, dot(p, p));
 COLOR = vec4(fondo * (0.78 - borde * 0.38), 1.0);
}
