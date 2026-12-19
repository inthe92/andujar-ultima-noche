shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;
uniform float chord;
void fragment(){
 vec2 p=2.*UV-1.;
 float r=length(p);
 if(r>1.) discard;
 float a=atan(p.y,p.x+0.00001);
 float sweep=fract((a+.035)*.63661977);
 float edge=clamp(chord/max(r,.15),.035,.16);
 float streak=pow(max(0.,1.-sweep*1.65),2.);
 float blade=1.-smoothstep(edge,edge+.016,sweep);
 vec3 steel=mix(vec3(.23,.29,.34),vec3(.69,.75,.73),step(sweep,.013));
 if(r>.83)steel=r<.91?vec3(.095,.12,.17):vec3(1.,.79,.23);
 if(r>.966)steel=vec3(1.,.97,.78);
 ALBEDO=steel;
 ALPHA=max(blade*.96,streak*.54)+.055;
 if(r<.073){ALBEDO=vec3(.36,.43,.42);ALPHA=1.;}
}
