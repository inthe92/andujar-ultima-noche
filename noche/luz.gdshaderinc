uniform sampler2D heat:filter_linear,repeat_disable;
uniform float noche_cine : hint_range(0.,1.) = 0.;
uniform float paleta_arcade : hint_range(0.,1.) = 0.;
varying vec3 world;
const float LUNA_ARCADE=1.55;
vec3 luz(vec3 c,vec3 p,vec3 eye,bool floor_tile){
 vec2 em=texture(heat,(p.xz+vec2(60.5,256.5))/768.).rg;
 float v=.9+.094*sin(TIME*9.+em.y*12.)+.045*cos(21.*TIME+p.x*.72);
 v=mix(v,1.,smoothstep(.98,1.,em.y));
 float warm=em.x*v*max(.35,1.-max(0.,p.y-4.)*.073);
 vec3 base=mix(c,vec3(dot(c,vec3(.2126,.7152,.0722))),paleta_arcade*.14);
 vec3 noct=base*mix(vec3(.21,.31,.52),vec3(.28,.35,.45),noche_cine)+mix(vec3(.005,.008,.024),vec3(.012,.014,.025),noche_cine);
 float d=distance(eye,p);
 float beam=(1.-smoothstep(1.,13.,d))*mix(.32,.095,noche_cine);
 vec3 hot=vec3(1.,.317,.076);
 warm*=mix(1.,.86,paleta_arcade);
 // Arcade: noche más clara y fuego con más alcance. Enemigos y objetos no pasan por aquí.
 noct*=mix(1.,LUNA_ARCADE,paleta_arcade);
 vec3 lit=noct+base*vec3(.8,.91,1.)*beam+(base*1.1+.095)*hot*warm;
 lit=mix(lit,lit*vec3(.90,.94,1.06),paleta_arcade);
 if(floor_tile){
  float t=fract(sin(dot(floor(p.xz*vec2(18.,30.)),vec2(7.21,17.13)))*1539.11);
  lit+=hot*warm*warm*(.06+.21*step(.81,t));
 }else{
  float a=fract(sin(dot(floor(p*vec3(.44,.34,.44)),vec3(5.5,13.2,9.3)))*1234.23);
  if(p.y>2.4 && c.b>c.r*1.15 && c.b>.22 && a>.68)lit+=hot*vec3(.89,.97,1.)*(.92+.08*v);
 }
 return lit;
}
