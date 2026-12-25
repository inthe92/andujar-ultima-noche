shader_type canvas_item;
render_mode unshaded;
// Aro de la rueda de armas: hierro, bronce y brasa. Todo por distancias, así que
// queda limpio en la pantalla de la Deck y en un monitor grande.
const int N = 8;
uniform float lado = 1.32; // lo que cubre el recuadro, en radios del aro
uniform float estado[N]; // 0 sellada, 1 sin conseguir, 2 seca, 3 lista
uniform float carga[N];
uniform float realce[N];
uniform int equipada = -1;
uniform int consejo = -1;
uniform float abre = 1.0;
uniform vec2 puntero = vec2(0.0);
const float DENTRO = 0.405;
const vec3 BRONCE = vec3(0.55,0.41,0.27);
const vec3 ORO = vec3(1.0,0.80,0.46);
float azar(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float ruido(vec2 p){
 vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(azar(i),azar(i+vec2(1.0,0.0)),f.x),mix(azar(i+vec2(0.0,1.0)),azar(i+vec2(1.0,1.0)),f.x),f.y);
}
float nube(vec2 p){return ruido(p)*0.5+ruido(p*2.1+7.3)*0.3+ruido(p*4.3+1.7)*0.2;}
float segmento(vec2 p,vec2 a,vec2 b){
 vec2 q=p-a;vec2 d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.0,1.0));
}
void fragment(){
 vec2 p=(UV-0.5)*2.0*lado;
 float r=length(p);
 float aa=fwidth(r)*1.2;
 float paso=TAU/float(N);
 float a=atan(p.x,-p.y)/paso;
 int k=int(mod(round(a)+float(N),float(N)));
 float h=realce[k];float e=estado[k];
 float canto=(0.5-abs(a-round(a)))*paso*r-0.013;
 float fuera=1.0+0.065*h;
 float d=min(min(fuera-r,r-DENTRO),canto);
 vec4 o=vec4(0.0);
 // Sombra que despega el aro de la escena.
 o.a=0.55*smoothstep(lado,0.92,r);
 // Chapa del sector.
 float grano=nube(p*vec2(26.0,9.0))*0.5+nube(p*5.0)*0.5;
 vec3 chapa=mix(vec3(0.055,0.040,0.036),vec3(0.135,0.103,0.086),smoothstep(DENTRO,1.0,r))*(0.72+0.56*grano);
 if(e<1.5)chapa*=0.52+0.12*step(0.5,fract((p.x+p.y)*17.0));
 // Brasa del elegido: sube desde el centro y respira.
 float llama=nube(vec2(a*3.4,r*6.0-TIME*0.9));
 float fuego=clamp((1.15-(r-DENTRO)/(fuera-DENTRO))*0.75+(llama-0.45)*0.9,0.0,1.0);
 vec3 brasa=mix(vec3(0.28,0.035,0.015),vec3(0.86,0.27,0.06),fuego*fuego)+vec3(0.55,0.30,0.08)*pow(fuego,5.0);
 chapa=mix(chapa,brasa,h*0.88);
 // Bisel: luz arriba, sombra abajo.
 float bisel=smoothstep(0.040,0.012,d)*smoothstep(0.0,0.010,d);
 chapa+=bisel*(0.10*sign(-p.y)*min(1.0,abs(p.y)*2.5)+0.02);
 vec3 filo=mix(e>1.5?BRONCE:BRONCE*0.42,ORO*1.05,h);
 if(k==equipada)filo=mix(filo,ORO,0.75);
 if(e>1.5&&e<2.5)filo=vec3(0.62,0.17,0.12);
 float linea=1.0-smoothstep(0.009,0.009+aa,abs(d-0.009));
 linea+=0.35*(1.0-smoothstep(0.0035,0.0035+aa,abs(d-0.030)));
 vec3 col=mix(chapa,filo,clamp(linea,0.0,1.0));
 float m=smoothstep(-aa,0.0,d);
 o=mix(o,vec4(col,0.965),m);
 // Resplandor alrededor del elegido.
 float cerca=max(0.0,-d);
 o.rgb=mix(o.rgb,vec3(1.0,0.42,0.12),(1.0-m)*h*exp(-cerca*26.0)*0.85);
 o.a=max(o.a,(1.0-m)*h*exp(-cerca*20.0)*0.8);
 // Munición: un arco por arma, justo por fuera.
 float banda=1.0-smoothstep(0.0105,0.0105+aa,abs(r-(fuera+0.042)));
 float t=(a-round(a))/0.5*0.5+0.5; // 0..1 a lo largo del sector
 float util=step(0.10,t)*step(t,0.90);
 if(banda*util>0.0&&e>1.5){
  float lleno=step((t-0.10)/0.80,carga[k]);
  vec3 c=carga[k]<0.22?vec3(1.0,0.27,0.17):ORO*0.92;
  o=mix(o,vec4(mix(vec3(0.16,0.12,0.10),c,lleno),1.0),banda*util);
 }
 // Arma buena contra lo que tienes más cerca: una muesca que late.
 if(k==consejo){
  vec2 q=vec2((a-round(a))*paso*r,r-(DENTRO+0.062));
  float rombo=abs(q.x)+abs(q.y);
  float v=1.0-smoothstep(0.026,0.026+aa,rombo);
  o=mix(o,vec4(ORO*(0.85+0.35*sin(TIME*9.0)),1.0),v);
 }
 // Centro.
 float ri=DENTRO-0.030;
 float dc=ri-r;
 vec3 fondo=vec3(0.043,0.030,0.029)*(0.8+0.4*grano)+vec3(0.20,0.035,0.012)*smoothstep(0.12,ri,r)*0.55;
 float estrella=9.0;
 for(int i=0;i<5;i++){
  float g=float(i)*TAU/5.0-PI*0.5+PI;float g2=g+TAU*2.0/5.0;
  estrella=min(estrella,segmento(p,vec2(cos(g),sin(g))*ri*0.90,vec2(cos(g2),sin(g2))*ri*0.90));
 }
 fondo+=vec3(0.36,0.050,0.020)*(1.0-smoothstep(0.004,0.004+aa*1.5,estrella))*0.42;
 float aro=1.0-smoothstep(0.0085,0.0085+aa,abs(dc-0.0085));
 fondo=mix(fondo,ORO*0.86,aro);
 float mc=smoothstep(-aa,0.0,dc);
 o=mix(o,vec4(fondo,0.98),mc);
 // Flecha que sigue a la palanca.
 float fz=length(puntero);
 if(fz>0.05){
  vec2 u=puntero/fz;vec2 q=vec2(dot(p,vec2(-u.y,u.x)),dot(p,u)-(DENTRO-0.045));
  float tri=max(abs(q.x)*1.25+q.y,-q.y);
  o=mix(o,vec4(ORO*1.1,1.0),(1.0-smoothstep(0.044,0.044+aa,tri))*smoothstep(0.05,0.30,fz));
 }
 o.a*=smoothstep(0.0,0.55,abre);
 COLOR=o;
}
