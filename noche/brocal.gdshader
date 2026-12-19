shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float opening;
void fragment(){
 vec2 p=floor((UV-.5)*220.)/110.;
 float a=atan(p.y,p.x);
 float d=length(p)+.016*sin(a*15.)+.009*cos(a*35.);
 float crack=abs(sin(a*7.+sin(d*19.)*.36));
 float r=opening*.56;
 if(d>r && (crack>.055 || d>opening*.93))discard;
 float rim=fract(a*2.865);
 float waves=sin(d*82.-TIME*5.+sin(a*6.));
 vec3 water=vec3(.007,.03,.044)+vec3(.04,.31,.23)*pow(max(0.,waves),4.)*d;
 vec3 stone=vec3(.32,.213,.16)*(.5+.43*sin(rim*3.14)+.13*sin(a*28.));
 ALBEDO=d>r?vec3(.018,.012,.02):(d>r-.075?stone:water);
}
