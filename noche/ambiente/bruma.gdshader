shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying float seed;
varying float fade;

void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 seed=fract(dot(p.xz,vec2(.219,.237)));
 float d=distance(CAMERA_POSITION_WORLD,p);
 fade=smoothstep(8.,23.,d)*(1.-smoothstep(68.,100.,d));
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(0.,1.,0.,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),vec4(p,1.));
}
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1231,.1157,.1397));
 q+=dot(q,q.yzx+19.19);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 a=floor(p);
 vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
 return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=floor(UV*vec2(100,160))/vec2(100,160);
 float h=1.-uv.y;
 vec2 p=uv*vec2(4.,6.)+vec2(seed*32.-TIME*.09,TIME*.37);
 float cloud=noise(p)*.65+noise(p*2.7)*.35;
 float wind=.15*h+.06*sin(5.*h+seed*8.-TIME*.48);
 float r=abs(uv.x-.36-wind)/(h*.22+.09);
 float alpha=(1.-smoothstep(.2,1.4,r+(.52-cloud)*1.7))*smoothstep(0.,.09,h)*(1.-smoothstep(.4,1.,h));
 ALBEDO=mix(vec3(.44,.119,.047),vec3(.125,.101,.14)*(.55+cloud),smoothstep(.02,.31,h));
 ALPHA=fade*alpha*.88;
}
