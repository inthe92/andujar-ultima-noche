shader_type spatial;
// Luz sobre la escena ya dibujada, sólo en la edición nativa. La calle y los
// demonios se pintan sin luz propia: aquí se reconstruye dónde está cada píxel y
// se le suma lo que le llega de fuegos, faroles, proyectiles y disparos.
// No toca texturas ni sprites, ni suaviza: lee y escribe el mismo píxel.
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
uniform sampler2D pantalla : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D hondo : hint_depth_texture, filter_nearest, repeat_disable;
const int MAX_LUCES = 18;
uniform int cuantas = 0;
uniform vec4 luz[MAX_LUCES]; // posición y alcance
uniform vec4 tono[MAX_LUCES]; // color con su fuerza y cuánto halo deja en el aire
uniform float oclusion = 1.0;
uniform float ambiente = 0.80;
uniform float entrada = 1.0;
void vertex(){
 POSITION=vec4(VERTEX.xy,1.0,1.0);
}
vec3 sitio(vec2 uv,mat4 ip,mat4 iv){
 vec4 v=ip*vec4(uv*2.0-1.0,texture(hondo,uv).r,1.0);
 return (iv*vec4(v.xyz/v.w,1.0)).xyz;
}
void fragment(){
 vec3 c=texture(pantalla,SCREEN_UV).rgb;
 float d=texture(hondo,SCREEN_UV).r;
 vec3 ojo=CAMERA_POSITION_WORLD;
 bool cielo=d<0.00002;
 vec3 p=sitio(SCREEN_UV,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
 vec3 rayo=p-ojo;
 float lejos=cielo?60.0:length(rayo);
 rayo=normalize(rayo);
 vec2 px=1.0/VIEWPORT_SIZE;
 vec3 n=vec3(0.0,1.0,0.0);
 float ao=0.0;
 if(!cielo){
  // De cada pareja de vecinos vale el más cercano en profundidad: así la normal
  // no se rompe en el borde de un sprite.
  vec3 e=sitio(SCREEN_UV+vec2(px.x,0.0),INV_PROJECTION_MATRIX,INV_VIEW_MATRIX)-p;
  vec3 o=p-sitio(SCREEN_UV-vec2(px.x,0.0),INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
  vec3 s=sitio(SCREEN_UV+vec2(0.0,px.y),INV_PROJECTION_MATRIX,INV_VIEW_MATRIX)-p;
  vec3 a=p-sitio(SCREEN_UV-vec2(0.0,px.y),INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
  n=normalize(cross(dot(s,s)<dot(a,a)?s:a,dot(e,e)<dot(o,o)?e:o));
  if(dot(n,rayo)>0.0)n=-n;
  if(oclusion>0.001 && lejos<34.0){
   float giro=6.2832*fract(52.9829*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
   float r=clamp(0.55/lejos,0.006,0.12);
   for(int i=0;i<8;i++){
    float k=(float(i)+0.5)/8.0;
    float g=giro+float(i)*2.39996;
    vec2 q=SCREEN_UV+vec2(cos(g)*VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,sin(g))*r*sqrt(k);
    vec3 v=sitio(q,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX)-p;
    float l=length(v);
    ao+=max(0.0,dot(n,v/max(l,0.001))-0.21)*(1.0-smoothstep(0.35,1.15,l));
   }
   ao=clamp(ao/8.0*2.1*oclusion,0.0,0.62)*(1.0-smoothstep(22.0,34.0,lejos));
  }
 }
 vec3 suma=vec3(0.0);
 vec3 aire=vec3(0.0);
 for(int i=0;i<cuantas;i++){
  vec3 v=luz[i].xyz-p;
  float r=luz[i].w;
  if(!cielo){
   float q=dot(v,v)/(r*r);
   if(q<1.0){
    float f=(1.0-q);f*=f;
    suma+=tono[i].rgb*f*(0.22+0.78*max(0.0,dot(n,normalize(v))));
   }
  }
  // Halo en el aire: lo cerca que pasa la mirada de la luz, si nada la tapa.
  if(tono[i].a>0.0){
   vec3 w=luz[i].xyz-ojo;
   float t=clamp(dot(w,rayo),0.0,lejos);
   vec3 m=ojo+rayo*t-luz[i].xyz;
   float rr=r*0.34;
   float h=max(0.0,1.0-dot(m,m)/(rr*rr));
   aire+=tono[i].rgb*h*h*h*tono[i].a;
  }
 }
 // Codo suave: tres fuegos juntos iluminan más que uno, pero no queman el suelo.
 suma/=1.0+0.42*max(suma.r,max(suma.g,suma.b));
 vec3 base=c*(1.0-ao);
 float lum=dot(c,vec3(0.2126,0.7152,0.0722));
 // Las zonas ya claras reciben menos: la luz abre la sombra, no quema la fachada.
 vec3 fin=cielo?c:base*ambiente+base*suma*2.0*(1.0-0.55*smoothstep(0.28,0.95,lum))+suma*0.009*(1.0-ao);
 fin+=aire;
 ALBEDO=mix(c,fin,entrada);
}
