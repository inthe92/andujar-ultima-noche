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
 // Cuatro marcas simétricas: la plataforma no impone un rumbo.
 float spokes=1.-smoothstep(.06,.17,abs(sin(a*2.)));
 float arrows=spokes*smoothstep(.22,.30,r)*(1.-smoothstep(.48,.60,r));
 vec3 c=vec3(.025,.036,.048)+vec3(.08,.72,1.0)*(inner*.90+wave*.3);
 c+=vec3(1.,.28,.045)*(rings*(.85+.9*pulse)+arrows*1.55);
 ALBEDO=c;
}
