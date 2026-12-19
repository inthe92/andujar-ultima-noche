shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float opening;
uniform bool drained;
void fragment(){
 vec2 p=floor((UV-.5)*220.)/110.;
 if(drained){
  vec2 q=abs(p*4.5)-vec2(1.65,2.8);
  float edge=max(q.x,q.y);
  if(edge<0.)discard;
  float noise=fract(sin(dot(floor(p*34.),vec2(35.7,51.3)))*987.3);
  float crack=abs(sin(atan(p.y,p.x)*11.+sin(length(p)*17.)*.46));
  if(edge>.17+noise*.34 && (crack>.049 || edge>1.43))discard;
  ALBEDO=vec3(.17,.115,.09)*(.32+noise*.8)*smoothstep(.0,.44,edge);
 }else{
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
}
