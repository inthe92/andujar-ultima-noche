shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
// 0 pentagrama de la detonación, 1 cráter con ascuas.
uniform int tipo=0;
uniform float fuerza=1.;
uniform float ascua=1.;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
float tramo(vec2 p,vec2 a,vec2 b){vec2 u=b-a;return length(p-a-u*clamp(dot(p-a,u)/dot(u,u),0.,1.));}
void fragment(){
 vec2 p=floor(UV*(tipo==0?220.:150.))/(tipo==0?220.:150.)*2.-1.;
 float r=length(p);
 if(tipo==0){
  float d=abs(r-.94);d=min(d,abs(r-.84));
  for(int i=0;i<5;i++){float a=1.2566*float(i*2)-1.5708;float b=a+2.5133;d=min(d,tramo(p,vec2(cos(a),sin(a))*.84,vec2(cos(b),sin(b))*.84));}
  float brillo=1.-smoothstep(.012,.022,d);float halo=(1.-smoothstep(.0,.13,d))*.45;
  ALBEDO=mix(vec3(1.,.13,.02),vec3(1.,.84,.42),brillo);
  ALPHA=max(brillo,halo)*fuerza*step(r,1.);
 }else{
  float borde=r+(nube(p*5.+3.)-.5)*.42;
  float hollin=1.-smoothstep(.45,.92,borde);
  float grieta=(1.-smoothstep(.0,.055,abs(nube(p*6.5)-.5)))*(1.-smoothstep(.25,.85,borde));
  ALBEDO=mix(vec3(.025,.018,.018),vec3(1.,.34,.05)*(.75+.25*sin(TIME*3.+p.x*8.)),grieta*ascua);
  ALPHA=clamp(hollin*.80,0.,1.)*fuerza;
 }
}
