shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform sampler2D atlas:source_color,filter_linear_mipmap,repeat_disable;
uniform int clase=0;
uniform float velas : hint_range(0.,1.)=1.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
vec2 mirror_uv(vec2 uv){return abs(fract(uv)*2.-1.);}
vec3 piedra_atlas(vec2 m){
 // Pigmento real del atlas de fachadas: muestra de sillería beige.
 vec2 q=mirror_uv(m*vec2(.73,.81)+vec2(.16,.42));
 return texture(atlas,(vec2(118.,360.)+q*vec2(20.,61.))/vec2(1536.,1024.)).rgb;
}
vec3 yeso_atlas(vec2 m){
 vec2 q=mirror_uv(m*.41+vec2(.13,.33));
 return texture(atlas,(vec2(482.,560.)+q*vec2(49.,105.))/vec2(1536.,1024.)).rgb;
}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec2 m=abs(n.y)>.75?world.xz:vec2(dot(world,normalize(cross(vec3(0.,1.,0.),n))),world.y);
 vec4 tex=texture(grano,m*.60);
 float gr=texture(grano,m*3.1).r;
 float broad=texture(grano,m*.105).r;
 vec3 c=COLOR.rgb;
 float rough=.86;
 float metal=0.;
 if(clase==0){
  // Cal, pátina irregular de siglos y humedad próxima al zócalo.
  vec3 yeso=yeso_atlas(m+vec2(sin(m.y*.6),cos(m.x*.38))*.24);
  float poro=clamp(dot(yeso,vec3(.30,.59,.11))/.53,.48,1.35);
  float eros=0.82+.14*tex.r+.11*broad+.045*gr;
  float humedad=(1.-smoothstep(.0,1.75,world.y))*(.2+.65*broad);
  float filtracion=smoothstep(.57,.84,texture(grano,m*vec2(.87,.098)).a);
  c*=eros*mix(1.,poro,.19)*(1.-humedad*.35-filtracion*.13);
 }else if(clase==1){
  // Sillares con variación de veta, árido, bordes y juntas finas.
  vec2 cel=m/vec2(.96,.43);
  cel.x+=mod(floor(cel.y),2.)*.5;
  float seed=hash(floor(cel));
  vec2 f=fract(cel+vec2(.018,.012)*(texture(grano,m*2.).rg-.5));
  float dist=min(min(f.x,1.-f.x)*2.2,min(f.y,1.-f.y));
  vec3 material=piedra_atlas(m);
  float pigmento=clamp(dot(material,vec3(.30,.59,.11))/.36,.55,1.45);
  float veta=texture(grano,m*vec2(.79,.44)).b;
  float bisel=(1.-smoothstep(.038,.081,dist))*smoothstep(.010,.038,dist);
  c*=(.72+.23*veta+.13*gr)*mix(1.,pigmento,.40)*(.81+.24*seed);
  c*=.64+.36*smoothstep(.004,.045,dist)+.10*bisel;
  rough=.9;
 }else if(clase==2){
  // Vetas largas del roble oscuro y barniz gastado, no ruido uniforme.
  vec2 veta_uv=vec2(world.x*.67,(world.y+world.z)*10.4);
  float veta=texture(grano,veta_uv+vec2(.17,sin(world.x*.7)*.30)).r;
  float estria=texture(grano,veta_uv*vec2(.37,2.7)).g;
  c*=.71+.28*veta+.09*estria+.10*tex.r;
  rough=.45+.21*tex.r;
 }else if(clase==3){
  c*=.67+.40*tex.r+.10*gr;
  rough=.43;metal=.43;
 }else if(clase==4){
  vec2 tile=world.xz/vec2(.94,.77);
  tile.x+=mod(floor(tile.y),2.)*.5;
  vec2 q=min(fract(tile),1.-fract(tile));
  float seam=smoothstep(.006,.021,min(q.x,q.y));
  float r=hash(floor(tile));
  vec3 stone=piedra_atlas(world.xz*.78+vec2(r*2.));
  float mott=clamp(dot(stone,vec3(.30,.59,.11))/.39,.60,1.35);
  c*=mix(.45,.75+.27*r,seam)*(.80+.24*tex.r)*mix(1.,mott,.50);
  // Solería de piedra pulida: brillo de las velas alineadas. Las manchas
  // se quedan fijadas en el suelo y el reflejo depende de la cámara.
  rough=mix(.88,.28+.15*tex.r,seam);
  metal=.025;
  if(velas>.01 && abs(world.x)<2.1 && world.z>-16.0 && world.z<17.15 && world.y<.10){
   float base_z=16.5;
   float fz=(base_z-world.z)/1.6;
   float nearest=clamp(round(fz),0.,20.);
   float glow=0.;
   float reflex=0.;
   vec3 eye=CAMERA_POSITION_WORLD;
   for(int side=0;side<2;side++){
    for(int j=-2;j<=2;j++){
     float index=clamp(nearest+float(j),0.,20.);
     float x=side==0?-.92:.92;
     float z=base_z-index*1.6;
     vec2 source=vec2(x,z);
     vec2 delta=world.xz-source;
     float flicker=.88+.085*sin(TIME*7.7+index*1.73+float(side)*2.8);
     glow+=exp(-dot(delta,delta)/.22)*flicker*.48;
     float h=.24;
     vec2 rp=mix(source,eye.xz,h/max(eye.y+h,.4));
     vec2 along=normalize(source-eye.xz+vec2(.0001));
     vec2 across=vec2(-along.y,along.x);
     vec2 v=world.xz-rp;
     float ext=.18+.035*distance(source,eye.xz);
     float a=dot(v,across)/(.070+.010*distance(source,eye.xz));
     float b=dot(v,along)/ext;
     reflex+=exp(-a*a-b*b)*flicker*.77;
    }
   }
   EMISSION=vec3(1.,.47,.10)*velas*(glow*.52+reflex*.79)*seam*(.72+.28*tex.r);
  }
 }else if(clase==6){
  c*=.86+.16*tex.r;
  EMISSION=c*vec3(1.,.58,.22)*(.28+.55*smoothstep(.04,.22,world.y));
  rough=.68;
 }else{
  c*=.79+.26*tex.r;
 }
 ALBEDO=c;
 ROUGHNESS=rough;
 METALLIC=metal;
}
