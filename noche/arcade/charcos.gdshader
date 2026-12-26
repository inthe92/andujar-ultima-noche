shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// Charco de aceite ardiendo, en el suelo. INSTANCE_CUSTOM: x semilla, y fuerza (0-1), z 1 si es rastro.
// Dorado y a manchas a propósito: la lava, que sí te quema, es roja y maciza.
varying flat vec3 dato;
varying flat float talla;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){dato=INSTANCE_CUSTOM.xyz;talla=length(MODEL_MATRIX[0].xyz);}
void fragment(){
 // Píxel gordo y del mismo tamaño en todos, como el resto de la ciudad.
 vec2 n=vec2(max(8.,floor(talla*2.*15.)));
 vec2 q=(floor(UV*n)+.5)/n*2.-1.;
 vec2 m=q*talla;
 float s=dato.x*61.;
 float r=length(q)+(nube(q*2.3+s)-.5)*.50;
 float dentro=1.-step(.74,r);
 float borde=smoothstep(.60,.74,r);
 // Llamas sueltas que corren por encima; en el borde, más.
 float a=nube(m*1.5+vec2(s,-TIME*.8))*.62+nube(m*4.2+vec2(TIME*.6,s-TIME*1.5))*.38;
 float fuego=step(mix(.62,.55,borde)-.06*dato.z,a)*step(.05,dato.y);
 float brillo=step(.70,nube(m*2.2+vec2(TIME*.12,s)));
 vec3 aceite=mix(vec3(.30,.17,.035),vec3(.72,.47,.11),brillo);
 aceite=mix(aceite,vec3(.10,.05,.02),borde*.8);
 aceite=mix(aceite,vec3(.05,.03,.025),dato.z);
 vec3 llama=mix(vec3(.95,.34,.05),vec3(1.,.78,.26),smoothstep(.62,.74,a));
 vec3 c=mix(aceite,llama,fuego);
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 c*=vec3(1.,.66,.46);
#endif
 ALBEDO=c;ALPHA=dentro*mix(mix(.50,.34,dato.z),.94,fuego)*smoothstep(0.,.35,dato.y);
}
