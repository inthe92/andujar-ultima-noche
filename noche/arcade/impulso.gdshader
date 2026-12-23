shader_type spatial;
render_mode unshaded,cull_disabled;
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 if(r>1.) discard;
 float a=atan(p.y,p.x);
 float pulse=.60+.40*sin(TIME*4.5);
 float arc=step(.16,fract(a*1.91+TIME*.3));
 float rings=(1.-smoothstep(.030,.055,abs(r-.83)))*arc;
 float inner=(1.-smoothstep(.023,.045,abs(r-.68)))*(.6+.4*sin(TIME*6.-r*14.));
 float wave=1.-smoothstep(.025,.055,abs(r-fract(TIME*.55)*.66));
 // Flecha doble: el avance es hacia el lado frontal (-Z).
 p.y=-p.y;
 float arrow=1.-smoothstep(.065,.105,abs(abs(p.x)*1.0+p.y+.12));
 arrow*=step(abs(p.x),.40)*step(p.y,.1)*step(-.63,p.y);
 float arrow2=1.-smoothstep(.065,.105,abs(abs(p.x)+p.y-.18));
 arrow2*=step(abs(p.x),.4)*step(p.y,.31)*step(-.28,p.y);
 vec3 c=vec3(.025,.036,.048)+vec3(.08,.72,1.0)*(inner*.90+wave*.3);
 c+=vec3(1.,.28,.045)*(rings*(.85+.9*pulse)+(arrow+arrow2)*1.55);
 ALBEDO=c;
}
