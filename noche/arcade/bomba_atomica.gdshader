shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D pintura:source_color,filter_nearest,repeat_disable;
uniform float calor=0.; // el morro se pone al rojo mientras cae
varying vec3 fuera;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void vertex(){fuera=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);}
void fragment(){
 vec4 t=texture(pintura,UV);
 vec3 n=normalize(fuera)*(FRONT_FACING?1.:-1.);
 vec3 ojo=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 // Luna fría por un lado, lava por debajo y un filo de luz en el contorno.
 float luna=max(0.,dot(n,normalize(vec3(.55,.62,.35))));
 float lava=max(0.,dot(n,normalize(vec3(-.6,-.45,-.3))));
 float filo=pow(1.-clamp(abs(dot(n,ojo)),0.,1.),2.4);
 vec3 luz=vec3(.86,.82,.84)+vec3(.80,.84,.95)*floor(luna*6.+.5)/6.+vec3(.55,.20,.07)*floor(lava*5.+.5)/5.+vec3(1.,.46,.16)*filo*.40;
 // alpha de la pintura: 1 luce sola (el pentagrama), .5 es chapa.
 float brasa=step(.75,t.a);
 vec3 c=mix(t.rgb*luz,t.rgb*(1.15+.25*sin(TIME*7.)),brasa);
 vec2 m=floor(UV*vec2(64.,64.));
 float quema=calor*smoothstep(.34,.0,UV.y)*(.72+.28*azar(m+floor(TIME*14.)));
 c=mix(c,mix(vec3(1.,.24,.03),vec3(1.,.86,.46),smoothstep(.45,1.,quema)),clamp(quema*(1.-brasa*.5),0.,1.)*.62);
 ALBEDO=c;
}
