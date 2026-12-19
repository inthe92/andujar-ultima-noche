shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform bool ground=false;
varying float seed;
void vertex(){
 seed=fract(dot(MODEL_MATRIX[3].xz,vec2(.028,.075)));
 if(!ground)MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV*2.-1.;
 float d=length(p);
 float pulse=fract(TIME*1.14+seed);
 float power=exp(-pow(abs(pulse-.14)*16.,2.))+.84*exp(-pow(abs(pulse-.4)*17.,2.));
 float glow=pow(max(0.,1.-d),2.);
 if(!ground)glow+=exp(-abs(p.y)*47.)*(1.-abs(p.x))+2.*exp(-d*21.);
 ALBEDO=mix(vec3(.026,.21,1.),vec3(.7,.94,1.),smoothstep(1.,3.,glow));
 ALPHA=clamp(glow*(.22+power)*(ground?.78:1.),0.,1.);
}
