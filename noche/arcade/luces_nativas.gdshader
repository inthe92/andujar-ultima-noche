shader_type spatial;
// Luz sobre la escena ya dibujada, sólo en la edición nativa. La calle y los
// demonios se pintan sin luz propia: aquí se reconstruye dónde está cada píxel y
// se le suma lo que le llega de fuegos, faroles, proyectiles y disparos.
// No toca texturas ni sprites, ni suaviza: lee y escribe el mismo píxel.
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
uniform sampler2D pantalla : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D hondo : hint_depth_texture, filter_nearest, repeat_disable;
const int MAX_LUCES = 32;
uniform int cuantas = 0;
const float SENTIDO = -1.0; // hacia arriba en la imagen
uniform vec4 luz[MAX_LUCES]; // posición y alcance
uniform vec4 tono[MAX_LUCES]; // color con su fuerza y cuánto halo deja en el aire
uniform float oclusion = 1.0;
uniform float ambiente = 0.80;
uniform float mojado = 0.0; // suelo húmedo: devuelve las luces
uniform float espejo = 0.0; // y además lo que se ve en pantalla, sólo en los charcos
uniform float sombras = 0.0; // sombra arrojada por los fuegos y faroles más cercanos
uniform float niebla = 0.0; // bruma baja que corre por la calle
uniform vec3 bruma = vec3(0.075,0.026,0.030);
uniform float relojes = 0.0;
uniform vec4 foco[MAX_LUCES]; // x: esta luz arroja sombra
uniform int finura = 9; // muestras por sombra
uniform int hondura = 15; // pasos del reflejo
uniform int recodos = 8; // muestras de la oclusión
uniform float perfil = 0.0; // filo rojo del cielo en lo que se recorta contra el fondo
uniform float brio = 1.0; // cuánto manda la luz de los fuegos sobre la general
uniform float relampago = 0.0; // tormenta lejana, sólo en ULTRA
uniform vec3 rayo_de = vec3(0.45,0.72,0.53);
uniform float entrada = 1.0;
// Lo que traen los rayos, si la gráfica los tiene: luz y hueco, rebote y reflejo.
uniform float rayos = 0.0;
uniform float rebota = 0.0;
uniform sampler2D rayos_luz : filter_nearest, repeat_disable;
uniform sampler2D rayos_rebote : filter_nearest, repeat_disable;
uniform sampler2D rayos_reflejo : filter_nearest, repeat_disable;
void vertex(){
 POSITION=vec4(VERTEX.xy,1.0,1.0);
}
vec3 sitio(vec2 uv,mat4 ip,mat4 iv){
 vec4 v=ip*vec4(uv*2.0-1.0,texture(hondo,uv).r,1.0);
 return (iv*vec4(v.xyz/v.w,1.0)).xyz;
}
float azar(vec2 p){
 p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);
 return fract(p.x*p.y);
}
float mancha(vec2 p){
 vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(azar(i),azar(i+vec2(1.0,0.0)),f.x),mix(azar(i+vec2(0.0,1.0)),azar(i+vec2(1.0)),f.x),f.y);
}
float fondo(vec2 uv,mat4 ip){
 vec4 v=ip*vec4(uv*2.0-1.0,textureLod(hondo,uv,0.0).r,1.0);
 return -v.z/v.w;
}
// Cuánto tapa lo que hay en pantalla entre este punto y la luz.
float tapa(vec3 p,vec3 hacia,float largo,float tramado,mat4 vista,mat4 proy,mat4 ip){
 float tramo=min(largo*0.85,finura>9?6.5:3.4);
 for(int i=0;i<finura;i++){
  float k=(float(i)+0.35+tramado*0.65)/float(finura);
  vec3 v=(vista*vec4(p+hacia*tramo*k*k,1.0)).xyz;
  if(v.z>-0.15)break;
  vec4 q=proy*vec4(v,1.0);vec2 uv=q.xy/q.w*0.5+0.5;
  if(uv.x<0.0||uv.y<0.0||uv.x>1.0||uv.y>1.0)break;
  float delante=-v.z-fondo(uv,ip);
  if(delante>0.07&&delante<0.75)return 1.0-0.55*k;
 }
 return 0.0;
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
  if(oclusion>0.001 && lejos<34.0 && rebota<0.5){
   float giro=6.2832*fract(52.9829*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
   float r=clamp(0.55/lejos,0.006,0.12);
   for(int i=0;i<recodos;i++){
    float k=(float(i)+0.5)/float(recodos);
    float g=giro+float(i)*2.39996;
    vec2 q=SCREEN_UV+vec2(cos(g)*VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,sin(g))*r*sqrt(k);
    vec3 v=sitio(q,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX)-p;
    float l=length(v);
    ao+=max(0.0,dot(n,v/max(l,0.001))-0.21)*(1.0-smoothstep(0.35,1.15,l));
   }
   ao=clamp(ao/float(recodos)*2.1*oclusion,0.0,0.62)*(1.0-smoothstep(22.0,34.0,lejos));
  }
 }
 float tramado=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
 // Charcos en rejilla de medio dedo, como el resto del dibujo, y sólo en lo llano.
 float agua=0.0;float charco=0.0;vec3 vuelta=vec3(0.0);
 if(!cielo&&mojado>0.001&&n.y>0.86&&lejos<30.0&&p.y<ojo.y-0.7){
  vec2 q=floor(p.xz*24.0)/24.0;
  float m=mancha(q*0.42)*0.65+mancha(q*1.35+7.3)*0.35;
  charco=smoothstep(0.50,0.62,m);
  agua=(0.22+0.78*charco)*mojado*(1.0-smoothstep(18.0,30.0,lejos));
  vec2 onda=(vec2(mancha(p.xz*3.1+relojes*0.22),mancha(p.zx*3.1-relojes*0.19))-0.5)*mix(0.10,0.022,charco);
  vuelta=reflect(rayo,normalize(vec3(onda.x,1.0,onda.y)));
 }
 float filo=0.0;
 if(perfil>0.001&&!cielo&&lejos<26.0){
  // Filo: el vecino de arriba o de los lados está mucho más lejos.
  float w=clamp(7.0/lejos,1.0,3.0);
  float g=max(fondo(SCREEN_UV+vec2(w*px.x,0.0),INV_PROJECTION_MATRIX),fondo(SCREEN_UV-vec2(w*px.x,0.0),INV_PROJECTION_MATRIX));
  g=max(g,fondo(SCREEN_UV+vec2(0.0,w*px.y*SENTIDO),INV_PROJECTION_MATRIX));
  float z=-(VIEW_MATRIX*vec4(p,1.0)).z;
  filo=smoothstep(0.9,2.6,g-z)*(1.0-smoothstep(15.0,26.0,lejos))*step(0.12,p.y);
 }
 vec3 brillo=vec3(0.0);
 vec3 suma=vec3(0.0);
 vec3 vuelve=vec3(0.0);
 if(rayos>0.5&&!cielo){
  vec4 l=textureLod(rayos_luz,SCREEN_UV,0.0);suma=l.rgb*1.12;
  if(rebota>0.5){ao=clamp((1.0-l.a)*0.78,0.0,0.70);vuelve=textureLod(rayos_rebote,SCREEN_UV,0.0).rgb;}
 }
 vec3 aire=vec3(0.0);
 for(int i=0;i<cuantas;i++){
  vec3 v=luz[i].xyz-p;
  float r=luz[i].w;
  if(!cielo){
   float q=dot(v,v)/(r*r);
   if(q<1.0&&rayos<0.5){
    float f=(1.0-q);f*=f;
    float cerca=length(v);vec3 hacia=v/max(cerca,0.001);
    float llega=0.22+0.78*max(0.0,dot(n,hacia));
    if(sombras>0.001&&foco[i].x>0.5&&lejos<26.0)llega*=1.0-sombras*tapa(p+n*0.035,hacia,cerca,tramado,VIEW_MATRIX,PROJECTION_MATRIX,INV_PROJECTION_MATRIX);
    suma+=tono[i].rgb*f*llega;
   }
   // La misma luz vista en el suelo mojado: una estela que apunta a quien mira.
   if(agua>0.001&&q<2.6){
    float t=max(0.0,dot(v,vuelta));
    vec3 m=v-vuelta*t;
    float ancho=0.20+0.055*t;
    brillo+=tono[i].rgb*exp(-dot(m,m)/(ancho*ancho))*(1.0-q/2.6);
   }
  }
  // Halo en el aire: lo cerca que pasa la mirada de la luz, si nada la tapa.
  if(tono[i].a>0.0){
   vec3 w=luz[i].xyz-ojo;
   float t=clamp(dot(w,rayo),0.0,lejos);
   vec3 m=ojo+rayo*t-luz[i].xyz;
   float rr=r*0.34;
   float h=max(0.0,1.0-dot(m,m)/(rr*rr));
   // Dentro del propio halo no se ve el halo: sólo sería un velo delante de los ojos.
   aire+=tono[i].rgb*h*h*h*tono[i].a*smoothstep(0.25,1.3,length(w)/rr);
  }
 }
 // Codo suave: tres fuegos juntos iluminan más que uno, pero no queman el suelo.
 suma/=1.0+0.80*max(suma.r,max(suma.g,suma.b));
 vec3 base=c*(1.0-ao);
 float lum=dot(c,vec3(0.2126,0.7152,0.0722));
 // Las zonas ya claras reciben menos: la luz abre la sombra, no quema la fachada.
 vec3 fin=cielo?c:base*ambiente+base*suma*2.0*brio*(1.0-0.55*smoothstep(0.28,0.95,lum))+suma*0.009*(1.0-ao);
 fin+=base*vuelve*rebota*(1.0-0.5*smoothstep(0.35,0.95,lum));
 fin+=filo*perfil*(c*vec3(1.5,0.55,0.42)+vec3(0.085,0.020,0.012)+suma*0.16);
 if(relampago>0.001)fin+=(cielo?vec3(0.20,0.055,0.06)*smoothstep(0.0,0.25,rayo.y+0.1):c*vec3(1.0,0.62,0.66)*(0.18+1.15*max(0.0,dot(n,rayo_de))))*relampago;
 if(agua>0.001){
  float raso=pow(1.0-clamp(-rayo.y,0.0,1.0),3.0);
  brillo/=1.0+0.5*max(brillo.r,max(brillo.g,brillo.b));
  fin=mix(fin,fin*0.72,charco*mojado)+brillo*agua*(0.16+0.50*raso);
  if(espejo>0.001&&charco>0.01&&lejos<(rebota>0.5?30.0:20.0)){
   vec3 visto=vec3(0.0);float hay=0.0;float paso=hondura>15?0.14:0.22;float s=0.12+paso*tramado;
   for(int i=0;i<hondura;i++){
    vec3 v=(VIEW_MATRIX*vec4(p+vuelta*s,1.0)).xyz;
    vec4 q=PROJECTION_MATRIX*vec4(v,1.0);vec2 uv=q.xy/q.w*0.5+0.5;
    if(v.z>-0.1||uv.x<0.0||uv.y<0.0||uv.x>1.0||uv.y>1.0)break;
    float delante=-v.z-fondo(uv,INV_PROJECTION_MATRIX);
    if(delante>0.0&&delante<max(0.35,paso*1.6)){
     visto=textureLod(pantalla,uv,0.0).rgb;
     vec2 b=smoothstep(vec2(0.0),vec2(0.08),uv)*smoothstep(vec2(0.0),vec2(0.08),1.0-uv);
     hay=b.x*b.y;break;
    }
    paso*=hondura>15?1.13:1.27;s+=paso;
   }
   // Lo que no está en pantalla lo ven los rayos: así el charco no se corta en el borde.
   if(rebota>0.5){vec4 r=textureLod(rayos_reflejo,SCREEN_UV,0.0);visto=mix(r.rgb,visto,hay);hay=max(hay,r.a);}
   fin=mix(fin,visto*0.85,hay*charco*espejo*(0.14+0.62*raso)*(1.0-(rebota>0.5?smoothstep(20.0,30.0,lejos):smoothstep(12.0,20.0,lejos))));
  }
 }
 if(niebla>0.001){
  // Integral exacta de una bruma que se deshace con la altura; se mueve despacio.
  const float ALTO=0.95;
  float l=min(lejos,42.0);
  float a=max(0.0,ojo.y)/ALTO;float b=max(0.0,ojo.y+rayo.y*l)/ALTO;
  float hueco=abs(rayo.y)>0.002?(exp(-a)-exp(-b))*ALTO/rayo.y:l*exp(-a);
  vec3 z=ojo+rayo*min(l*0.55,12.0);
  float corre=0.45+1.1*mancha(z.xz*0.16+vec2(relojes*0.075,relojes*0.03))*mancha(z.zx*0.37-vec2(relojes*0.05,0.0)+3.1)*1.7;
  float velo=(1.0-exp(-abs(hueco)*0.085*corre))*smoothstep(3.0,11.0,lejos)*niebla;
  // La bruma es de la calle: el mar de lava y la Sierra traen su propia calima.
  velo*=cielo?0.0:1.0-smoothstep(36.0,74.0,lejos);
  fin=mix(fin,bruma+suma*0.10,min(velo,0.55));
 }
 // Se funde como una pantalla: aviva lo oscuro y no lava lo que ya tiene luz.
 aire/=1.0+max(aire.r,max(aire.g,aire.b));
 fin+=aire*(1.0-0.75*smoothstep(0.05,0.55,dot(fin,vec3(0.2126,0.7152,0.0722))));
 ALBEDO=mix(c,fin,entrada);
}
