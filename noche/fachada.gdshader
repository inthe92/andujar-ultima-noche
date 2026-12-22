shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D relief : filter_nearest_mipmap, repeat_enable;
uniform sampler2D surfaces : filter_nearest_mipmap, repeat_enable;
uniform sampler2D heat : filter_linear, repeat_disable;

// 0 uses the architectural atlas, 1 uses brickwork, 2 uses cut stone.
uniform int surface_kind;
uniform bool residencial=false;
uniform float noche_cine : hint_range(0.,1.) = 0.;
uniform float luz_interior : hint_range(0., 2.) = 0.78;
uniform bool arenisca = false;
uniform float limestone : hint_range(0.0, 1.0) = 0.0;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 dp_x = dFdx(world);
	vec3 dp_y = dFdy(world);
	vec2 uv_x = dFdx(UV);
	vec2 uv_y = dFdy(UV);
	vec3 eye_ray = CAMERA_POSITION_WORLD - world;
	vec3 face = normalize(cross(dp_x, dp_y));
	face = dot(face, eye_ray) < 0.0 ? -face : face;
	vec3 across = normalize(cross(vec3(0.0, 1.0, 0.0), face));
	float uv_direction = sign(uv_x.x * uv_y.y - uv_x.y * uv_y.x);
	vec3 tangent = normalize((dp_x * uv_y.y - dp_y * uv_x.y) * uv_direction);
	vec3 down = normalize((dp_y * uv_x.x - dp_x * uv_y.x) * uv_direction);

	vec4 ink = surface_kind == 2 ? vec4(1.0) : texture(sheet, UV);
	vec4 surface = surface_kind == 0 ? texture(relief, UV) : vec4(0.5, 0.5, 1.0, 1.0);
	vec2 metres = vec2(dot(world, across), -world.y);
	vec4 grains = texture(surfaces, metres * 0.39 + vec2(dot(world, face) * 0.12, 0.27));
	vec4 weather = texture(surfaces, metres * vec2(0.103, 0.199) + vec2(0.39, 0.17));
	if (ink.a < 0.50) {
		discard;
	}

	float stone = limestone;
	float clay = smoothstep(0.14, 0.53, ink.r - ink.g) * smoothstep(0.42, 0.62, ink.r);
	float mineral = mix(mix(grains.r, grains.g, clay), mix(grains.r, grains.b, 0.46), stone);
	float recess = 1.0 - surface.a;
	float ground_damp = (1.0 - smoothstep(0.1, 1.15, world.y)) * (0.34 + 0.54 * weather.r);
	float streak = smoothstep(0.27, 0.68, weather.a);
	float weathering = (0.72 + mineral * 0.51) * (0.74 + 0.53 * weather.r);
	weathering *= 1.0 - ground_damp * 0.48 - streak * 0.18;
	vec3 albedo = ink.rgb * COLOR.rgb * mix(0.87 + grains.a * 0.27, weathering, surface.a);
	if (arenisca && UV.x < 0.30 && UV.y > 0.16) {
		// Staggered sandstone courses. Fade joints at distance to avoid shimmer.
		vec2 course = metres / vec2(1.05, 0.48);
		course.x += mod(floor(course.y), 2.0) * 0.5;
		vec2 seam = min(fract(course), 1.0 - fract(course));
		float mortar = 1.0 - smoothstep(0.008, 0.052, min(seam.x * 2.0, seam.y));
		float detail = 1.0 - smoothstep(14.0, 40.0, length(eye_ray));
		albedo *= vec3(1.22, 1.10, 1.06) * (0.86 + 0.36 * grains.b - detail * mortar * 0.38);
	}
	if (surface_kind == 1) {
		// Mortar grooves and chipped edges come from the full-size tile, with
		// the former atlas contributing only its base palette.
		float masonry = mix(grains.g, grains.b, stone);
		albedo = COLOR.rgb * mix(mix(vec3(0.24, 0.12, 0.075), vec3(0.26, 0.24, 0.215), stone), mix(vec3(1.0, 0.81, 0.64), vec3(0.94, 0.92, 0.86), stone), masonry);
		albedo *= (0.68 + 0.61 * weather.r) * (0.98 - 0.26 * ground_damp);
	} else if (surface_kind == 2) {
		float edge = smoothstep(0.0, 0.29, UV.y) * (1.0 - smoothstep(0.76, 1.0, UV.y));
		albedo *= 0.61 + 0.39 * edge;
		albedo += vec3(0.14, 0.10, 0.06) * (1.0 - smoothstep(0.0, 0.17, UV.y)) * (0.38 + mineral);
	}

	vec2 profile = (surface.rg - vec2(0.5)) * 2.0;
	vec3 normal = surface_kind == 0 ? normalize(face + tangent * profile.x + down * profile.y) : face;
	float lunar = 0.64 + 0.47 * max(0.0, dot(normal, normalize(vec3(0.54, 0.58, -0.61))));
	float bevel = 0.75 + 0.25 * dot(normal, face);
	vec2 glow = texture(heat, (world.xz + vec2(60.5, 256.5)) / 768.0).rg;
	float flicker = 0.91 + 0.079 * sin(TIME * 9.0 + glow.y * 12.0) + 0.039 * cos(TIME * 21.0 + world.x * 0.72);
	float fire = glow.x * flicker * max(0.26, 1.0 - max(0.0, world.y - 3.0) * 0.103);
	float fire_response = 0.63 + 0.37 * max(0.0, dot(normal, normalize(face - vec3(0.0, 1.15, 0.0))));
	float near_fill = (1.0 - smoothstep(0.9, 14.0, length(eye_ray))) * mix(0.31,0.09,noche_cine);
	vec3 moon = albedo * (mix(vec3(0.30,0.39,0.55),vec3(0.145,0.215,0.34),noche_cine) * lunar + vec3(0.7, 0.79, 0.88) * near_fill);
	vec3 ember = (albedo * 0.92 + vec3(0.025, 0.016, 0.012)) * vec3(1.0, 0.45, 0.22) * fire * fire_response;
	float reflection = pow(max(0.0, dot(normal, normalize(eye_ray))), 4.0);
	vec3 glass = (vec3(0.26, 0.105, 0.052) * fire * reflection
		+ vec3(0.014, 0.021, 0.032) * (1.0 - reflection * 0.7)) * recess;
	ALBEDO = ((moon + ember) * bevel + glass) * surface.b + vec3(0.006, 0.009, 0.018);

	// Coordenadas de balcones dentro de las ocho fachadas del Centro.
	if (residencial && abs(face.y)<.2) {
		vec2 atlas=UV*vec2(480.,320.);
		float block=floor(atlas.x/120.)+4.*floor(atlas.y/160.);
		vec2 q=mod(atlas,vec2(120.,160.));
		vec2 win=(q-vec2(8.,3.))/vec2(34.5,35.);
		if (block==0.) win=(q-vec2(8.,7.))/vec2(35.,42.);
		if (block==1.) win=(q-vec2(8.,3.))/vec2(35.,35.);
		if (block==6.) win=(q-vec2(2.,11.))/vec2(39.,40.);
		vec2 pane=fract(win);
		float seed=fract(sin(dot(floor(win),vec2(19.2,33.7))+block*3.1+floor(dot(world,face)+.5))*459.87);
		float light=smoothstep(.58,.85,seed)*(1.-smoothstep(.23,.48,ink.g));
		float frame=step(.164,abs(pane.x-.5))+step(.215,abs(pane.y-.46));
		if (win.y>=0. && win.y<(block==0.?2.:3.) && block!=5. && frame<.5) {
			float mullion=smoothstep(.014,.032,abs(pane.x-.5)) * smoothstep(.015,.04,abs(pane.y-.43));
			ALBEDO+=vec3(1.65,.61,.16)*luz_interior*light*mullion*(.58+ink.g*2.);
		}
	}
}
