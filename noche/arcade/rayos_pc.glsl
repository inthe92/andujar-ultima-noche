#[raygen]
#version 460
#extension GL_EXT_ray_tracing : require
// Rayos de verdad, sólo en gráficas con trazado por hardware. Por cada píxel ya
// dibujado: qué luces le llegan sin nada en medio, cuánta le devuelve lo que tiene
// alrededor y qué se ve en los charcos. No pinta: lo suma luces_nativas.
layout(set=0,binding=0) uniform accelerationStructureEXT mundo;
layout(set=0,binding=1) uniform sampler2D hondo;
layout(set=0,binding=2) uniform sampler2D pantalla;
layout(set=0,binding=3,rgba16f) uniform writeonly image2D luz_sale;
layout(set=0,binding=4,rgba16f) uniform writeonly image2D rebote_sale;
layout(set=0,binding=5,rgba16f) uniform writeonly image2D reflejo_sale;
layout(set=0,binding=6,std140) uniform Datos{
 mat4 inv_proj;mat4 cam;mat4 vp;mat4 vp_antes;
 vec4 ojo; // w: reloj
 ivec4 cuenta; // luces, rayos de sombra, rebotes, reflejos
 vec4 res; // ancho, alto, cuadro, suelo mojado
 vec4 cielo; // w: ambiente
 vec4 luz[32];vec4 tono[32];vec4 foco[32];
}d;
struct Toque{vec3 n;float t;vec3 c;float brilla;};
layout(location=0) rayPayloadEXT Toque toque;
const uint TAPA=gl_RayFlagsTerminateOnFirstHitEXT|gl_RayFlagsSkipClosestHitShaderEXT|gl_RayFlagsCullBackFacingTrianglesEXT|gl_RayFlagsOpaqueEXT;
vec3 sitio(vec2 uv){
 vec4 v=d.inv_proj*vec4(uv*2.0-1.0,textureLod(hondo,uv,0.0).r,1.0);
 return (d.cam*vec4(v.xyz/v.w,1.0)).xyz;
}
bool libre(vec3 o,vec3 v,float largo){
 if(largo<0.05)return true;
 toque.t=1.0;
 traceRayEXT(mundo,TAPA,0xff,0,0,0,o,0.015,v,largo,0);
 return toque.t<0.0;
}
float azar(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float mancha(vec2 p){
 vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(azar(i),azar(i+vec2(1.0,0.0)),f.x),mix(azar(i+vec2(0.0,1.0)),azar(i+vec2(1.0)),f.x),f.y);
}
mat3 base(vec3 n){
 vec3 a=abs(n.y)<0.9?vec3(0.0,1.0,0.0):vec3(1.0,0.0,0.0);
 vec3 t=normalize(cross(a,n));return mat3(t,cross(n,t),n);
}
// Lo que devuelve la superficie que ha tocado el rayo. Si se ve en pantalla, con su
// dibujo de verdad; si no, con el color medio de su textura.
vec3 devuelve(vec3 o,vec3 v,int focos){
 vec3 p=o+v*toque.t;vec3 n=toque.n;vec3 c=toque.c;float brilla=toque.brilla;
 if(dot(n,v)>0.0)n=-n;
 if(brilla>0.5)return c*2.6;
 vec4 q=d.vp*vec4(p,1.0);
 c*=0.36;
 if(q.w>0.1){
  vec2 uv=q.xy/q.w*0.5+0.5;
  if(all(greaterThan(uv,vec2(0.004)))&&all(lessThan(uv,vec2(0.996)))&&distance(sitio(uv),p)<0.12+q.w*0.012)c=textureLod(pantalla,uv,0.0).rgb;
 }
 vec3 s=vec3(0.0);float mejor=0.0;vec3 suya=vec3(0.0);vec3 donde=vec3(0.0);
 for(int i=0;i<d.cuenta.x;i++){
  vec3 w=d.luz[i].xyz-p;float r=d.luz[i].w;float k=dot(w,w)/(r*r);
  if(k>=1.0)continue;
  float l=length(w);vec3 a=d.tono[i].rgb*(1.0-k)*(1.0-k)*(0.12+0.88*max(0.0,dot(n,w/max(l,0.001))));
  s+=a;float m=max(a.r,max(a.g,a.b));
  if(m>mejor){mejor=m;suya=a;donde=w;}
 }
 // La luz más fuerte se comprueba: si no, los rebotes atraviesan las paredes.
 if(focos>0&&mejor>0.02){float l=length(donde);if(!libre(p+n*0.03,donde/l,l-0.55))s-=suya;}
 return c*(d.cielo.w+2.0*s/(1.0+0.5*max(s.r,max(s.g,s.b))));
}
void main(){
 ivec2 px=ivec2(gl_LaunchIDEXT.xy);vec2 paso=1.0/d.res.xy;vec2 uv=(vec2(px)+0.5)*paso;
 float z=textureLod(hondo,uv,0.0).r;
 if(z<0.00002){imageStore(luz_sale,px,vec4(0.0,0.0,0.0,1.0));imageStore(rebote_sale,px,vec4(0.0));imageStore(reflejo_sale,px,vec4(0.0));return;}
 vec3 p=sitio(uv);vec3 rayo=p-d.ojo.xyz;float lejos=length(rayo);rayo/=lejos;
 vec3 e=sitio(uv+vec2(paso.x,0.0))-p;vec3 o=p-sitio(uv-vec2(paso.x,0.0));
 vec3 s=sitio(uv+vec2(0.0,paso.y))-p;vec3 a=p-sitio(uv-vec2(0.0,paso.y));
 ivec2 fin=ivec2(d.res.xy)-1;
 bool der=px.x<fin.x&&(px.x==0||dot(e,e)<dot(o,o));bool abajo=px.y<fin.y&&(px.y==0||dot(s,s)<dot(a,a));
 vec3 n=cross(abajo?s:a,der?e:o);float lado=length(n);
 if(!(lado>1e-12))n=-rayo;else n/=lado;
 if(dot(n,rayo)>0.0)n=-n;
 vec3 sale=p+n*(0.02+0.0022*lejos);
 // Trama de 4×4 que el filtro deshace entera, girada en cada cuadro.
 int orden=(px.x&3)+4*(px.y&3);
 const int BAYER[16]=int[](0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5);
 float trama=(float(BAYER[orden])+0.5)/16.0;
 float giro=fract(trama+d.res.z*0.61803399);
 float giro2=fract(float(BAYER[15-orden])/16.0+d.res.z*0.75487767);
 vec3 suma=vec3(0.0);int gastados=0;
 for(int i=0;i<d.cuenta.x;i++){
  vec3 v=d.luz[i].xyz-p;float r=d.luz[i].w;float q=dot(v,v)/(r*r);
  if(q>=1.0)continue;
  float cerca=length(v);vec3 hacia=v/max(cerca,0.001);
  float f=(1.0-q);f*=f;f*=0.22+0.92*max(0.0,dot(n,hacia));
  vec3 llega=d.tono[i].rgb*f;
  if(d.foco[i].x>0.5&&gastados<d.cuenta.y&&max(llega.r,max(llega.g,llega.b))>0.012){
   gastados++;
   // Una llama no es un punto: de ahí la penumbra.
   float g=6.2831853*fract(giro+float(i)*0.381966);float k=0.24*sqrt(giro2);
   vec3 w=d.luz[i].xyz+vec3(cos(g)*k,sin(g*1.7)*k*0.8,sin(g)*k)-sale;float l=length(w);
   if(!libre(sale,w/l,l-0.55))continue;
  }
  suma+=llega;
 }
 vec3 vuelve=vec3(0.0);float hueco=0.0;
 int rebotes=lejos<46.0?d.cuenta.z:0;
 mat3 b=base(n);
 for(int i=0;i<rebotes;i++){
  float u=fract(giro+float(i)*0.7548777);float w=fract(giro2+float(i)*0.5698403);
  float r=sqrt(u);float g=6.2831853*w;
  vec3 v=b*vec3(cos(g)*r,sin(g)*r,sqrt(max(0.0,1.0-u)));
  toque.t=-1.0;
  traceRayEXT(mundo,gl_RayFlagsCullBackFacingTrianglesEXT|gl_RayFlagsOpaqueEXT,0xff,0,0,0,sale,0.01,v,18.0,0);
  if(toque.t<0.0){vuelve+=d.cielo.rgb;hueco+=1.0;}
  else{
   hueco+=smoothstep(0.0,1.5,toque.t);
   vuelve+=devuelve(sale,v,d.cuenta.z>1?1:0);
  }
 }
 if(rebotes>0){vuelve/=float(rebotes);hueco/=float(rebotes);}else hueco=1.0;
 // Una chispa suelta no puede encender un cuadro de 4×4.
 vuelve/=max(1.0,max(vuelve.r,max(vuelve.g,vuelve.b))/1.6);
 imageStore(luz_sale,px,vec4(suma,hueco));
 imageStore(rebote_sale,px,vec4(vuelve,1.0));
 vec4 visto=vec4(0.0);
 if(d.cuenta.w>0&&d.res.w>0.001&&n.y>0.86&&lejos<30.0&&p.y<d.ojo.y-0.7){
  vec2 q=floor(p.xz*24.0)/24.0;
  float charco=smoothstep(0.50,0.62,mancha(q*0.42)*0.65+mancha(q*1.35+7.3)*0.35);
  if(charco>0.01){
   vec2 onda=(vec2(mancha(p.xz*3.1+d.ojo.w*0.22),mancha(p.zx*3.1-d.ojo.w*0.19))-0.5)*mix(0.10,0.022,charco);
   vec3 v=reflect(rayo,normalize(vec3(onda.x,1.0,onda.y)));
   toque.t=-1.0;
   traceRayEXT(mundo,gl_RayFlagsOpaqueEXT,0x01,0,0,0,sale,0.01,v,60.0,0);
   visto=toque.t<0.0?vec4(d.cielo.rgb*1.6,0.55):vec4(devuelve(sale,v,0),1.0);
  }
 }
 imageStore(reflejo_sale,px,visto);
}

#[miss]
#version 460
#extension GL_EXT_ray_tracing : require
struct Toque{vec3 n;float t;vec3 c;float brilla;};
layout(location=0) rayPayloadInEXT Toque toque;
void main(){toque.t=-1.0;}

#[closest_hit]
#version 460
#extension GL_EXT_ray_tracing : require
struct Toque{vec3 n;float t;vec3 c;float brilla;};
layout(location=0) rayPayloadInEXT Toque toque;
layout(set=0,binding=7,std430) readonly buffer Puntos{float v[];}puntos;
layout(set=0,binding=8,std430) readonly buffer Cual{uint m[];}cual;
layout(set=0,binding=9,std430) readonly buffer Colores{vec4 c[];}colores;
vec3 punto(int i){return vec3(puntos.v[i*3],puntos.v[i*3+1],puntos.v[i*3+2]);}
void main(){
 toque.t=gl_HitTEXT;
 if(gl_InstanceCustomIndexEXT==0){
  int i=gl_PrimitiveID*3;vec3 a=punto(i);
  toque.n=normalize(cross(punto(i+1)-a,punto(i+2)-a));
  vec4 c=colores.c[cual.m[gl_PrimitiveID]];toque.c=c.rgb;toque.brilla=c.a;
 }else{
  // Un demonio: bulto oscuro y tibio.
  toque.n=-gl_WorldRayDirectionEXT;toque.c=vec3(0.20,0.07,0.05);toque.brilla=0.0;
 }
}
