shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
#include "res://noche/arcade/glifos.gdshaderinc"
// El círculo que la sostiene, arrastrado por el suelo. Aquí no hay versos, que se pisan:
// son signos inventados, tres trazos sobre una rejilla de tres por tres.
uniform vec3 frio:source_color=vec3(.56,1.,.90);
uniform float fuerza=1.;
uniform float calma=0.; // conduciendo queda sólo el aro de fuera
vec2 clavo(float h){float k=floor(h*9.);return vec2(.22)+.28*vec2(mod(k,3.),floor(k/3.));}
float signo(vec2 p){
 vec2 c=floor(p);vec2 f=fract(p);float d=1.;vec2 a=clavo(azarg(c+3.1));
 for(int i=1;i<4;i++){vec2 b=clavo(azarg(c+float(i)*13.7));d=min(d,trazo(f,a,b));a=b;}
 return 1.-step(.065,d);
}
float aro(float r,float en,float g){return 1.-smoothstep(g*.6,g,abs(r-en));}
float banda(vec2 p,float r,float r0,float r1,float cuantos,float gira){
 if(r<r0||r>r1)return 0.;
 return signo(vec2(fract(atan(p.y,p.x)/6.28318+.5+gira)*cuantos,(r1-r)/(r1-r0)));
}
void fragment(){
 vec2 p=(floor(UV*640.)+.5)/320.-1.;float r=length(p);
 float d=max(aro(r,.97,.012),max(aro(r,.80,.010),aro(r,.52,.010))*(1.-calma));float solo=1.-calma;
 d=max(d,banda(p,r,.82,.95,32.,TIME*.012));d=max(d,banda(p,r,.415,.505,32.,-TIME*.02)*.8)*mix(1.,step(.955,r),calma);
 // Estrella de siete puntas.
 float e=1.;
 for(int i=0;i<7;i++){float a=float(i)*6.28318*3./7.-TIME*.05;float b=a+6.28318*3./7.;
  // En cada punta, un sello con su letra.
  vec2 k=p-.655*vec2(cos(a),sin(a));if(length(k)<.075){d=max(d,aro(length(k),.066,.009));if(abs(k.x)<.036&&abs(k.y)<.046)d=max(d,signo(vec2(float(i)*4.+1.,0.)+(k/vec2(.072,.092)+.5)));}
  e=min(e,trazo(p,.80*vec2(cos(a),sin(a)),.80*vec2(cos(b),sin(b))));}
 d=max(d*mix(1.,step(.955,r)*.8,calma),(1.-smoothstep(.006,.011,e))*.8*solo);
 float velo=(1.-smoothstep(.1,1.,r))*.09;
 ALBEDO=frio*(d*(.42+.25*sin(TIME*1.5-r*7.))+velo)*fuerza*step(r,1.);
}
