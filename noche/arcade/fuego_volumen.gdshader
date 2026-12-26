shader_type spatial;
// Fuego y humo con cuerpo: se recorre la caja por dentro y se suma lo que arde y lo que
// tapa. Sale de hoguera_viva, la hoguera de Historia, con columna de humo y explosiones.
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;
uniform sampler3D turbulencia : filter_linear, repeat_enable;
uniform sampler2D hondo : hint_depth_texture, filter_nearest, repeat_disable;
uniform int pasos = 28;
instance uniform float clase = 0.0; // 0 hoguera, 1 explosión, 2 chorro de llamas
instance uniform float edad = 0.0; // explosión: de 0 a 1
instance uniform float fuerza = 1.0;
instance uniform float fase = 0.0;
varying vec3 caja;
void vertex(){caja=VERTEX;}
vec3 ascua(float k){
 vec3 c=mix(vec3(0.30,0.012,0.003),vec3(1.25,0.17,0.012),smoothstep(0.05,0.42,k));
 c=mix(c,vec3(2.10,0.80,0.10),smoothstep(0.36,0.72,k));
 return mix(c,vec3(2.9,2.15,0.95),smoothstep(0.72,1.0,k));
}
void fragment(){
 mat4 dentro=inverse(MODEL_MATRIX);
 vec3 ojo=(dentro*vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
 vec3 dir=normalize(caja-ojo);
 vec3 div=mix(dir,vec3(0.00001),lessThan(abs(dir),vec3(0.00001)));
 vec3 a=(vec3(-0.5)-ojo)/div;vec3 b=(vec3(0.5)-ojo)/div;
 vec3 e=min(a,b);vec3 s=max(a,b);
 float inicio=max(0.0,max(e.x,max(e.y,e.z)));float fin=min(s.x,min(s.y,s.z));
 float z=texture(hondo,SCREEN_UV).r;
 if(z>0.000001){
  vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,z,1.0);
  vec4 q=dentro*INV_VIEW_MATRIX*vec4(v.xyz/v.w,1.0);
  fin=min(fin,dot(q.xyz-ojo,dir));
 }
 if(fin<=inicio)discard;
 vec3 metros=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 float dt=(fin-inicio)/float(pasos);float real=dt*length(dir*metros);
 float trama=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
 // A 24 cuadros por segundo, como los dibujos.
 float t=floor(TIME*24.0)/24.0+fase*7.0;
 vec3 suma=vec3(0.0);float tapa=0.0;
 for(int i=0;i<pasos;i++){
  if(tapa>0.985)break;
  vec3 p=ojo+dir*(inicio+(float(i)+trama)*dt);vec3 m=p*metros;
  float y=p.y+0.5;float llama=0.0;float humo=0.0;float calor=0.0;
  if(clase<0.5){
   float h=m.y+metros.y*0.5;
   float g=texture(turbulencia,m*vec3(0.30,0.20,0.30)+vec3(fase,-t*0.34,fase*0.6)).r;
   float f=texture(turbulencia,m*vec3(0.85,0.46,0.85)+vec3(0.0,-t*0.92,fase)).r;
   float n=texture(turbulencia,m*vec3(1.9,1.05,1.9)+vec3(fase,-t*1.6,0.0)).r;
   float medio=metros.x*0.30;float alto=metros.x*0.88;
   float k=clamp(h/alto,0.0,1.3);
   vec2 q=m.xz-(vec2(g,f)-0.5)*(0.35+1.5*k)*medio;
   // Lenguas: el borde se deshilacha y sube a tirones.
   float campo=(1.0-length(q)/(medio*(1.12-0.62*k)))+(f-0.5)*(0.75+1.5*k)+(n-0.5)*(0.30+0.75*k)-k*0.62;
   llama=smoothstep(0.02,0.30,campo)*smoothstep(0.0,0.18,h)*(1.0-smoothstep(1.0,1.3,k));
   calor=clamp(campo*0.95+0.34*(1.0-k)+(n-0.5)*0.35,0.0,1.0);
   vec2 v=vec2(0.05*h*h,(g-0.5)*h*0.55);float ancho=medio*(0.62+h*0.20);
   humo=exp(-dot(m.xz-v,m.xz-v)/(ancho*ancho))*smoothstep(alto*0.42,alto*0.95,h)*(1.0-smoothstep(0.62,0.98,y))*smoothstep(0.34,0.70,g*0.55+f*0.45)*1.15;
  }else if(clase<1.5){
   float g=texture(turbulencia,m*0.34+vec3(fase,-edad*0.35,fase)).r;
   float f=texture(turbulencia,m*0.95+vec3(0.0,-edad*0.7,fase)).r;
   float r=0.5*(1.0-pow(1.0-edad,3.0))+0.03;
   float campo=1.0-length(p-vec3(0.0,edad*0.10-0.05,0.0))/r+(g-0.5)*1.25+(f-0.5)*0.75;
   float viva=1.0-smoothstep(0.16,0.60,edad);
   llama=smoothstep(0.0,0.30,campo)*viva;calor=clamp(campo*1.25+0.32-edad*1.25+(f-0.5)*0.5,0.0,1.0);
   humo=smoothstep(0.0,0.45,campo)*smoothstep(0.10,0.42,edad)*(1.0-smoothstep(0.62,1.0,edad))*1.5;
  }else{
   // Chorro: de la boca (−z) hacia delante, abriéndose.
   float l=0.5-p.z;
   float g=texture(turbulencia,m*0.55+vec3(fase,0.0,t*1.9)).r;
   float f=texture(turbulencia,m*1.5+vec3(0.0,fase,t*3.1)).r;
   float r=(0.05+0.42*l);
   float campo=1.0-length(p.xy-vec2(0.0,l*l*0.10))/r+(g-0.5)*(0.5+1.3*l)+(f-0.5)*(0.4+0.8*l)-l*l*0.55;
   llama=smoothstep(0.0,0.28,campo)*smoothstep(0.0,0.05,l)*(1.0-smoothstep(0.86,1.0,l));calor=clamp(campo*0.9+0.5*(1.0-l),0.0,1.0);
   humo=smoothstep(0.55,0.95,l)*smoothstep(0.0,0.4,campo)*0.35;
  }
  float orilla=1.0-smoothstep(0.42,0.5,max(abs(p.x),clase>1.5?abs(p.y):abs(p.z)));
  llama*=orilla*fuerza;humo*=orilla*fuerza;
  float dl=llama*5.5;float dh=humo*2.3;float d=dl+dh;
  if(d<0.004)continue;
  // Tinta en escalones: el fuego sigue siendo un dibujo.
  calor=floor(calor*9.0+0.5)/9.0;
  float cerca=clase<0.5?1.0-smoothstep(metros.x*0.6,metros.x*1.5,m.y+metros.y*0.5):1.0-smoothstep(0.35,0.8,edad);
  vec3 hollin=mix(vec3(0.020,0.017,0.019),vec3(0.26,0.075,0.022),cerca*0.75);
  vec3 c=(ascua(calor)*dl+hollin*dh)/d;
  float alfa=1.0-exp(-d*real);
  suma+=(1.0-tapa)*c*alfa;tapa+=(1.0-tapa)*alfa;
 }
 if(tapa<0.01)discard;
 ALBEDO=suma/tapa;ALPHA=tapa;
}
