shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix;
// A real low-poly mesh per particle, with a soft silhouette and HDR vertex colors.
void fragment() {
 float interior=abs(dot(normalize(NORMAL),normalize(VIEW)));
 ALBEDO=COLOR.rgb*mix(.72,1.18,interior);
 ALPHA=COLOR.a*smoothstep(.04,.78,interior);
}
