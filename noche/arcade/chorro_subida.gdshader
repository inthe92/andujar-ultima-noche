shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
 float alto=1.-UV.y*2.; // el cilindro sin tapas usa media textura
 vec2 m=floor(vec2(UV.x*28.,UV.y*60.+TIME*34.));
 float raya=step(.72,azar(vec2(m.x,floor(m.y/7.))));
 float base=1.-clamp(alto,0.,1.);
 ALBEDO=mix(vec3(.01,.16,1.),vec3(.10,.55,1.),raya)*(.14+.62*raya)*base*base;
}
