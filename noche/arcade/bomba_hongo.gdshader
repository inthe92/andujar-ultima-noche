shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
// Hongo nuclear en un solo plano: tallo, cabeza que rueda sobre sí misma y falda
// de polvo. u es su edad, de 0 a 1.
uniform float u=0.;
uniform float fuerza=1.;
uniform float semilla=0.;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
// Coliflor: bultos redondos a dos escalas.
float bulto(vec2 p){
 float d=1.;vec2 k=floor(p);
 for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 c=k+vec2(float(x),float(y));vec2 o=vec2(azar(c),azar(c+7.3));d=min(d,length(p-c-o));}
 return 1.-d;
}
void fragment(){
 vec2 px=vec2(150.,165.);
 vec2 q=(floor(UV*px)+.5)/px;
 vec2 p=vec2((q.x-.5)*2.,1.-q.y);          // x -1..1, y 0 en el suelo..1 arriba
 float sube=1.-pow(1.-clamp(u*1.25,0.,1.),2.2);
 float alto=mix(.10,.70,sube);              // centro de la cabeza
 vec2 rad=mix(vec2(.16,.10),vec2(.70,.205),sube);
 vec2 c=(p-vec2(0.,alto))/rad;
 // Fuera de cabeza, tallo, anillo y falda no hay nada: no se gasta ruido en ello.
 if(length(c)>1.42 && p.y>.13 && abs(p.x)>.78)discard;
 // La cabeza gira hacia fuera: los bultos bajan por el borde y suben por el centro.
 float lado=sign(p.x);
 vec2 g=vec2(abs(c.x)*2.3-u*1.9,c.y*1.8+(abs(c.x)-.5)*u*5.);
 float b=bulto(g+vec2(lado*3.+semilla,semilla))*.62+bulto(g*2.3+4.+semilla)*.38;
 float cabeza=1.-length(vec2(c.x,c.y*(c.y<0.?1.35:1.)))+(b-.5)*.62;
 // Tallo: ancho en la base, cintura y otra vez ancho bajo la cabeza.
 float h=clamp(p.y/max(alto,.05),0.,1.);
 float ancho=mix(.17,.40,pow(1.-h,3.))*(.45+.55*sube)+.10*smoothstep(.72,1.,h);
 float bt=bulto(vec2(p.x*7.,p.y*9.-u*9.));
 float tallo=(1.-abs(p.x)/ancho)+(bt-.55)*.55;tallo*=step(p.y,alto+.02);
 // Anillo de vapor a media altura y falda de polvo pegada al suelo.
 float ra=mix(.1,.62,sube);vec2 a=(p-vec2(0.,alto*.60))/vec2(ra,.045);
 float anillo=(1.-abs(length(a)-.86)*3.2)+(nube(p*vec2(16.,40.))-.5)*.8;
 vec2 f=(p-vec2(0.,.035))/vec2(mix(.15,.98,sube),.085);
 float falda=1.-length(f)+(bulto(vec2(p.x*8.-lado*u*7.,p.y*14.))-.5)*.75;
 float cuerpo=max(cabeza,max(tallo*.8,falda));
 float vapor=step(.35,anillo)*(1.-smoothstep(.35,.8,u))*.55;
 // Relieve: luz arriba, sombra en las grietas y fuego por dentro.
 float rel=cabeza>=max(tallo*.8,falda)?b:(tallo*.8>falda?bt:.5);
 float vivo=1.-smoothstep(.05,1.,u);
 float brasa=clamp(vivo*1.35+(1.-rel)*.75-.42-max(0.,c.y)*.16*step(alto-.2,p.y),0.,1.);
 brasa=floor(brasa*7.)/6.;
 vec3 humo=mix(vec3(.10,.035,.035),vec3(.62,.30,.20),floor(clamp(rel*1.1+c.y*.16,0.,1.)*6.)/6.);
 vec3 fuego=mix(vec3(.62,.07,.02),vec3(1.,.44,.07),smoothstep(0.,.5,brasa));
 fuego=mix(fuego,vec3(1.,.95,.70),smoothstep(.55,1.,brasa));
 vec3 col=mix(humo,fuego,smoothstep(.08,.5,brasa));
 float hay=step(.03,cuerpo);
 ALBEDO=mix(vec3(1.,.80,.60),col,hay);
 ALPHA=max(hay,vapor*(1.-hay))*fuerza*step(.0,p.y)*step(abs(p.x),.995);
}
