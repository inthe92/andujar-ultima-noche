shader_type spatial;
// Un rayo y el resplandor que deja en las nubes. Se suma a lo que haya detrás.
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled,blend_add;
uniform sampler2D hoja : source_color,filter_linear_mipmap;
uniform float azimut=0.;
uniform float casilla=0.;
uniform float fuerza=0.;
uniform float ancho=.62; // tangentes: medio ancho del plano y cota de arriba
uniform float cima=.80;
void vertex(){
 vec3 d=vec3(sin(azimut),0.,-cos(azimut))+vec3(cos(azimut),0.,sin(azimut))*VERTEX.x*ancho+vec3(0.,1.,0.)*mix(.02,cima,VERTEX.y*.5+.5);
 POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*d*50.,1.);
 POSITION.z=(CLIP_SPACE_FAR+.00001)*POSITION.w;
}
void fragment(){
 vec2 p=UV*2.-1.;
 float halo=exp(-dot(p*vec2(1.5,.9)+vec2(0.,.25),p*vec2(1.5,.9)+vec2(0.,.25))*2.6);
 halo*=smoothstep(1.,.72,abs(p.x))*smoothstep(1.,.72,abs(p.y));
 // El dibujo ocupa el centro del plano, con su proporción.
 float x=p.x*ancho/(cima*.1875)*.5+.5;vec3 c=vec3(0.);
 if(x>.004&&x<.996){c=textureGrad(hoja,vec2((casilla+x)*.25,UV.y),dFdx(UV)*.6,dFdy(UV)*.6).rgb;}
 ALBEDO=(c*1.35+vec3(.42,.075,.03)*halo)*fuerza;
}
