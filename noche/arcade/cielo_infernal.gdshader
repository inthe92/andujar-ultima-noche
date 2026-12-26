shader_type sky;
// Bóveda pintada, quieta: una lectura por píxel (dos cerca del cenit). Lo que se
// mueve va aparte, en cielo_capas: aquí no hay TIME y no se rehace la radiancia.
uniform sampler2D boveda : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float brillo : hint_range(.3,1.3) = .86;
uniform vec3 horizonte : source_color = vec3(.40,.095,.040);
const float SUELO=.035; // seno de la elevación donde empieza el dibujo
void sky(){
 vec3 d=normalize(EYEDIR);
 float alto=asin(clamp(d.y,-1.,1.))/(PI*.5);
 // La lámina casa consigo misma: dos repeticiones dan la vuelta entera.
 vec2 uv=vec2(atan(d.x,-d.z)/PI+.5,clamp(1.-(alto-SUELO)/(1.-SUELO),.002,.998));
 // Gradientes continuos al cruzar el azimut ±PI: sin raya en la junta.
 vec2 gx=dFdx(uv);vec2 gy=dFdy(uv);gx.x-=2.*round(gx.x*.5);gy.x-=2.*round(gy.x*.5);
 vec3 tinta=textureGrad(boveda,uv,gx,gy).rgb;
 // Encima de la cabeza el cilindro se pellizca: allí, el techo de nubes en plano.
 float techo=smoothstep(.52,.76,alto);
 if(techo>0.){
  vec2 q=d.xz/(d.y+.25);q=vec2(q.x*.42,.03+.30*abs(fract(q.y*.32+.25)*2.-1.));
  tinta=mix(tinta,texture(boveda,q).rgb,techo);
 }
 COLOR=mix(horizonte,tinta*brillo,smoothstep(-.03,.07,d.y));
}
