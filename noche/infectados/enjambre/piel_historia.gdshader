shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
 vec2 uv=UV;
 float ring=pow(.5+.5*cos(uv.y*6.283185*2.7),7.);
 float motas=hash(floor(uv*vec2(69.,23.)));
 float vena=pow(.5+.5*sin(uv.x*31.4+sin(uv.y*1.6)*2.1),12.);
 ALBEDO=COLOR.rgb*(.78+.22*motas)*(1.-.32*ring)+vec3(.055,.014,.006)*vena;
 EMISSION=ALBEDO*.64;
 ROUGHNESS=.22+.20*ring;
 SPECULAR=.74;
}
