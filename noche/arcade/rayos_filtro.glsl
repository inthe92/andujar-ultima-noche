#[compute]
#version 450
// Limpia el grano de los rayos: junta los 16 vecinos de la trama que están en el mismo
// plano y lo mezcla con lo que ese punto del mundo tenía en el cuadro anterior.
layout(local_size_x=8,local_size_y=8) in;
layout(set=0,binding=1) uniform sampler2D hondo;
layout(set=0,binding=2) uniform sampler2D luz_cruda;
layout(set=0,binding=3) uniform sampler2D rebote_crudo;
layout(set=0,binding=4) uniform sampler2D luz_antes;
layout(set=0,binding=5) uniform sampler2D rebote_antes;
layout(set=0,binding=6,std140) uniform Datos{
 mat4 inv_proj;mat4 cam;mat4 vp;mat4 vp_antes;
 vec4 ojo;ivec4 cuenta;vec4 res;vec4 cielo;
 vec4 luz[32];vec4 tono[32];vec4 foco[32];
}d;
layout(set=0,binding=7,rgba16f) uniform writeonly image2D luz_sale;
layout(set=0,binding=8,rgba16f) uniform writeonly image2D rebote_sale;
vec3 sitio(ivec2 q){
 vec2 uv=(vec2(q)+0.5)/d.res.xy;
 vec4 v=d.inv_proj*vec4(uv*2.0-1.0,texelFetch(hondo,q,0).r,1.0);
 return (d.cam*vec4(v.xyz/v.w,1.0)).xyz;
}
void main(){
 ivec2 px=ivec2(gl_GlobalInvocationID.xy);ivec2 fin=ivec2(d.res.xy)-1;
 if(any(greaterThan(px,fin)))return;
 float z=texelFetch(hondo,px,0).r;
 if(z<0.00002){imageStore(luz_sale,px,vec4(0.0,0.0,0.0,1.0));imageStore(rebote_sale,px,vec4(0.0));return;}
 vec3 p=sitio(px);float lejos=distance(p,d.ojo.xyz);
 vec3 e=sitio(min(px+ivec2(1,0),fin))-p;vec3 o=p-sitio(max(px-ivec2(1,0),ivec2(0)));
 vec3 s=sitio(min(px+ivec2(0,1),fin))-p;vec3 a=p-sitio(max(px-ivec2(0,1),ivec2(0)));
 // En el borde de la imagen falta un vecino: vale el del otro lado.
 bool der=px.x<fin.x&&(px.x==0||dot(e,e)<dot(o,o));bool abajo=px.y<fin.y&&(px.y==0||dot(s,s)<dot(a,a));
 vec3 n=cross(abajo?s:a,der?e:o);n/=max(length(n),1e-9);
 float grosor=0.03+0.004*lejos;
 vec4 suma=vec4(0.0);float peso=0.0;vec4 menor=vec4(1e6);vec4 mayor=vec4(-1e6);
 vec3 vuelve=vec3(0.0);float peso_r=0.0;vec3 menor_r=vec3(1e6);vec3 mayor_r=vec3(-1e6);
 for(int y=-2;y<2;y++)for(int x=-2;x<2;x++){
  ivec2 q=clamp(px+ivec2(x,y),ivec2(0),fin);
  float w=exp(-abs(dot(n,sitio(q)-p))/grosor)+0.0001;
  vec4 c=texelFetch(luz_cruda,q,0);suma+=c*w;peso+=w;
  if(w>0.3){menor=min(menor,c);mayor=max(mayor,c);}
  // El rebote es ancho y suave: mismo dibujo de trama, cuatro veces más lejos.
  q=clamp(px+ivec2(x,y)*5+ivec2(2),ivec2(0),fin);
  vec3 lado=sitio(q)-p;
  w=exp(-abs(dot(n,lado))/grosor)*exp(-dot(lado,lado)*0.35)+0.0001;
  vec3 r=texelFetch(rebote_crudo,q,0).rgb;vuelve+=r*w;peso_r+=w;
  menor_r=min(menor_r,r);mayor_r=max(mayor_r,r);
 }
 suma/=peso;vuelve/=peso_r;
 if(any(isnan(suma))||any(isinf(suma)))suma=vec4(0.0,0.0,0.0,1.0);
 if(any(isnan(vuelve))||any(isinf(vuelve)))vuelve=vec3(0.0);
 vec4 q=d.vp_antes*vec4(p,1.0);vec2 uv=q.xy/q.w*0.5+0.5;
 if(d.cielo.w>=0.0&&d.res.z>0.5&&q.w>0.1&&all(greaterThan(uv,vec2(0.0)))&&all(lessThan(uv,vec2(1.0)))){
  vec4 viejo=textureLod(rebote_antes,uv,0.0);
  // En .a va la distancia de entonces: si no es la misma superficie, no vale.
  if(abs(viejo.a-q.w)<0.06*q.w+0.08){
   vec4 l=clamp(textureLod(luz_antes,uv,0.0),menor-0.02,mayor+0.02);
   suma=mix(l,suma,0.22);
   vuelve=mix(clamp(viejo.rgb,menor_r,mayor_r),vuelve,0.08);
  }
 }
 vec4 aqui=d.vp*vec4(p,1.0);
 imageStore(luz_sale,px,suma);imageStore(rebote_sale,px,vec4(vuelve,aqui.w));
}
