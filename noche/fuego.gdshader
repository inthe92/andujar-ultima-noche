shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
uniform float phase;
uniform bool positioned;
float hash(vec2 p){return fract(sin(dot(p,vec2(31.713,87.211)))*17682.61);}
float N(vec2 uv){
 vec2 p=floor(uv),v=smoothstep(vec2(0.),vec2(1.),fract(uv));
 return mix(mix(hash(p),hash(p+vec2(1,0)),v.x),mix(hash(p+vec2(0,1)),hash(p+vec2(1,1)),v.x),v.y);
}
void vertex(){
 vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
 VERTEX=right*VERTEX.x+vec3(0.,VERTEX.y,0.);
}
void fragment(){
 vec2 u=floor(UV*vec2(68.,128.))/vec2(68.,128.);
 float y=1.-u.y;
 float t=floor(TIME*19.)/19.+phase;
 if(positioned)t+=dot(MODEL_MATRIX[3].xz,vec2(.73,.41));
 float x=u.x-.5-.19*y*sin(phase+2.*y+.4*t);
 vec2 p=vec2(x*7.,-y*5.+t*2.7);
 float a=N(p)*.49+N(p*2.2)*.32+N(p*5.7)*.19;
 float f=1.04-abs(x)*1.95-y*1.58+(a-.54)*1.55;
 float smoke=smoothstep(.07,.49,a-.98*abs(x))*smoothstep(.13,.41,y)*(1.-smoothstep(.52,.97,y));
 vec3 c=mix(vec3(.126,.079,.13),vec3(.51,.21,.115),max(0.,1.-y*2.)*a);
 float opacity=.82*smoke;
 if(f>.17){
  c=vec3(.87,.094,.035);
  if(f>.29)c=vec3(1.,.29,.032);
  if(f>.47)c=vec3(1.,.57,.055);
  if(f>.65)c=vec3(1.,.83,.21);
  if(f>.82)c=vec3(1.,.98,.68);
  opacity=.98;
 }
 if(hash(floor(vec2(x*55.,y*93.-t*21.)))>.992 && abs(x)<.31 && y<.75){c=vec3(1.,.63,.19);opacity=1.;}
 if(opacity<.02)discard;
 ALBEDO=c;
 ALPHA=opacity*(1.-smoothstep(.37,.5,abs(u.x-.5)));
}
