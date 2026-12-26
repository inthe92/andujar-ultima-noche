shader_type spatial;
// Nubarrones sueltos, cada uno en su plano del cielo. Sólo cuestan los píxeles
// que tapan. INSTANCE_CUSTOM: casilla, azimut, elevación y medio tamaño (radianes;
// negativo, en espejo). COLOR: deriva y giro (radianes/s), bruma y presencia.
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled,blend_mix;
uniform sampler2D hoja : source_color,filter_linear_mipmap;
uniform float reloj=0.;
uniform float relampago=0.;
uniform vec3 rayo_de=vec3(0.,1.,0.);
varying flat vec2 casilla;
varying flat vec3 trato; // bruma, presencia, cerca del rayo
void vertex(){
 float az=INSTANCE_CUSTOM.y+reloj*COLOR.r;float el=INSTANCE_CUSTOM.z;float k=INSTANCE_CUSTOM.w;
 float g=reloj*COLOR.g;vec2 v=mat2(vec2(cos(g),sin(g)),vec2(-sin(g),cos(g)))*VERTEX.xy;
 vec3 c=vec3(sin(az)*cos(el),sin(el),-cos(az)*cos(el));
 vec3 lado=vec3(cos(az),0.,sin(az));vec3 alto=vec3(-sin(az)*sin(el),cos(el),cos(az)*sin(el));
 vec3 d=c+(lado*v.x+alto*v.y)*tan(abs(k));
 if(k<0.){UV.x=1.-UV.x;}
 float n=floor(INSTANCE_CUSTOM.x+.5);casilla=vec2(mod(n,3.),floor(n/3.));
 float hay=COLOR.a;float luz=relampago*smoothstep(.35,1.,dot(normalize(c),normalize(rayo_de)));
 // La calavera se insinúa, se cuaja un rato y se deshace; un rayo cerca la descubre.
 if(n==4.){hay*=clamp(smoothstep(.45,.95,sin(reloj*.085+.6))+luz*.8,0.,1.);}
 trato=vec3(COLOR.b,hay,luz);
 POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*d*50.,1.);
 POSITION.z=(CLIP_SPACE_FAR+.00001)*POSITION.w;
}
void fragment(){
 vec2 uv=(casilla+clamp(UV,.004,.996))/vec2(3.,2.);
 vec4 c=textureGrad(hoja,uv,dFdx(UV)/vec2(3.,2.),dFdy(UV)/vec2(3.,2.));
 float a=c.a*trato.y;
 if(a<.01){discard;}
 float claro=dot(c.rgb,vec3(.3,.5,.2));
 vec3 t=c.rgb*vec3(.92,.66,.62);
 t=mix(t,vec3(.17,.030,.018),trato.x*(1.-smoothstep(.12,.5,c.r-c.b)));
 t+=(vec3(1.,.42,.26)*claro*1.5+vec3(.16,.03,.015))*trato.z;
 ALBEDO=t;ALPHA=a;
}
