shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D grit : filter_nearest_mipmap,repeat_enable;
uniform float floor_height;
varying vec3 local;
void vertex(){
	local=VERTEX;
}
void fragment(){
	vec2 uv=floor(UV*160.)/160.;
	float grain=texture(grit,uv).r;
	vec3 ink=COLOR.rgb*(.64+.92*grain);
	if(abs(local.y-floor_height)<.003 && local.z>0.){
		vec2 joint=abs(fract(local.xz*vec2(.5,.75))-.5);
		ink*=1.-.33*smoothstep(.486,.5,max(joint.x,joint.y));
		ink+=vec3(.08,.22,.21)*(1.-smoothstep(3.9,5.7,length(local.xz-vec2(-6.,4.35))));
	}
	if(COLOR.r>.85 || COLOR.g>.85)ink=mix(ink,COLOR.rgb,.72);
	ALBEDO=ink;
}
