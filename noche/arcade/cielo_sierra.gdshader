shader_type spatial;
// Sierra Morena ardiendo, alrededor de todo el mapa. El cerro del Cabezo sale una
// sola vez, al norte; el resto de la vuelta son las otras lomas, en espejo.
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled,blend_mix;
uniform sampler2D lamina : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 horizonte : source_color = vec3(.40,.095,.040);
uniform float reloj=0.;
uniform float relampago=0.;
uniform bool cabezo=true; // desde el propio Santuario no se ve a sí mismo
const float RESTO=.54;
const float VUELTA=1.+8.*RESTO;
const float ERMITA=.325;
void vertex(){
 POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*VERTEX*50.,1.);
 POSITION.z=(CLIP_SPACE_FAR+.00001)*POSITION.w;
}
void fragment(){
 float x=UV.x*VUELTA;vec2 g=vec2(dFdx(x),dFdy(x));x=mod(x+ERMITA,VUELTA);float alto=1.;
 float u=x;
 if(x>1.||!cabezo){
  float k=cabezo?(x-1.)/RESTO:x*10./VUELTA;float f=fract(k);
  u=1.-RESTO*(mod(floor(k),2.)<1.?f:1.-f);
  alto=1.-.34*pow(sin(PI*(cabezo?(x-1.)/(VUELTA-1.):x/VUELTA)*3.),2.);
 }
 float v=1.-(1.-UV.y)/alto;
 vec4 c=v<.004?vec4(0.):textureGrad(lamina,vec2(u,min(v,.996)),vec2(g.x,dFdx(v)),vec2(g.y,dFdy(v)));
 float fuego=smoothstep(.30,.75,c.r-c.b);
 c.rgb*=1.+fuego*(.30+.24*sin(reloj*5.3+x*61.)*sin(reloj*3.1+v*23.));
 c.rgb+=c.rgb*vec3(1.4,.5,.3)*relampago;
 // Al pie, la calima de la lava: por ahí se une con el mar.
 ALBEDO=mix(c.rgb*.92,horizonte,smoothstep(.45,.98,v)*.97);
 ALPHA=c.a;
}
