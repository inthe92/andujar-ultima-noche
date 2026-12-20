shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D radial : filter_linear, repeat_disable;
varying vec4 light_tint;

void vertex() {
    light_tint = INSTANCE_CUSTOM;
    vec3 center = MODEL_MATRIX[3].xyz;
    vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
    // Parallel to the image plane, with the original depth test against the street.
    vec4 view = VIEW_MATRIX * vec4(center, 1.);
    view.xy += VERTEX.xy * size;
    view.z += .025;
    POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
    ALBEDO = light_tint.rgb;
    ALPHA = texture(radial, UV).r * light_tint.a;
}
