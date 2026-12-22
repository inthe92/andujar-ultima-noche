// Interior mapping: cruces con las seis caras de una habitación virtual y
// cajas simples de mobiliario. El rayo parte del cristal y entra en el edificio.
// No hay geometría ni luces reales detrás de la fachada.
float hash_interior(vec2 p) {return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
vec3 dir_segura(vec3 d) {
 return vec3(abs(d.x)<.0001?(d.x<0.?-.0001:.0001):d.x,
             abs(d.y)<.0001?(d.y<0.?-.0001:.0001):d.y,
             abs(d.z)<.0001?.0001:d.z);
}
void mueble_virtual(vec3 o,vec3 d,vec3 mn,vec3 mx,float tipo,inout float cerca,inout vec3 normal,inout float material) {
 vec3 lo=(mn-o)/d;
 vec3 hi=(mx-o)/d;
 vec3 e=min(lo,hi),s=max(lo,hi);
 float t=max(e.x,max(e.y,e.z));
 float salida=min(s.x,min(s.y,s.z));
 if(t>=.001 && t<salida && t<cerca) {
  cerca=t;
  normal=e.x>e.y && e.x>e.z?vec3(-sign(d.x),0.,0.):e.y>e.z?vec3(0.,-sign(d.y),0.):vec3(0.,0.,-sign(d.z));
  material=tipo;
 }
}
// Descartar el grupo entero cuando el rayo no atraviesa sus límites.
bool grupo_visible(vec3 o,vec3 d,vec3 mn,vec3 mx,float cerca) {
 vec3 lo=(mn-o)/d,hi=(mx-o)/d;
 vec3 e=min(lo,hi),s=max(lo,hi);
 float entrada=max(e.x,max(e.y,e.z));
 float salida=min(s.x,min(s.y,s.z));
 return salida>max(entrada,.001) && entrada<cerca;
}
// Cilindro con tapas: las mesas son redondas vistas desde cualquier ángulo.
void cilindro_virtual(vec3 o,vec3 d,vec2 c,float radio,float y0,float y1,float tipo,inout float cerca,inout vec3 normal,inout float material) {
 vec2 q=o.xz-c;
 float a=max(.00001,dot(d.xz,d.xz));
 float b=dot(q,d.xz);
 float cc=dot(q,q)-radio*radio;
 float disc=b*b-a*cc;
 if(disc>=0.) {
  float raiz=sqrt(disc);
  for(int j=0;j<2;j++) {
   float t=(-b+(j==0?-raiz:raiz))/a;
   float y=o.y+d.y*t;
   if(t>.001 && t<cerca && y>=y0 && y<=y1) {
    vec2 n=normalize(q+d.xz*t);
    cerca=t;normal=vec3(n.x,0.,n.y);material=tipo;
   }
  }
 }
 for(int j=0;j<2;j++) {
  float y=j==0?y0:y1;
  float t=(y-o.y)/d.y;
  vec2 h=q+d.xz*t;
  if(t>.001 && t<cerca && dot(h,h)<=radio*radio) {
   cerca=t;normal=vec3(0.,j==0?-1.:1.,0.);material=tipo;
  }
 }
}
void silla_virtual(vec3 o,vec3 d,vec2 centro,float ang,inout float cerca,inout vec3 normal,inout float material) {
 float c=cos(ang),s=sin(ang);
 vec2 p=o.xz-centro;
 vec3 ol=vec3(c*p.x+s*p.y,o.y,-s*p.x+c*p.y);
 vec3 dl=dir_segura(vec3(c*d.x+s*d.z,d.y,-s*d.x+c*d.z));
 if(!grupo_visible(ol,dl,vec3(-.25,0.,-.26),vec3(.25,.95,.25),cerca)) return;
 float antes=cerca;
 // Asiento, respaldo, travesaño y cuatro patas finas de madera.
 mueble_virtual(ol,dl,vec3(-.23,.41,-.22),vec3(.23,.48,.22),6.,cerca,normal,material);
 mueble_virtual(ol,dl,vec3(-.23,.72,-.25),vec3(.23,.92,-.19),6.,cerca,normal,material);
 mueble_virtual(ol,dl,vec3(-.23,.61,-.24),vec3(.23,.66,-.19),3.,cerca,normal,material);
 for(int j=0;j<4;j++) {
  float x=j%2==0?-.19:.19;
  float z=j<2?-.19:.19;
  mueble_virtual(ol,dl,vec3(x-.025,.01,z-.025),vec3(x+.025,j<2?.92:.43,z+.025),3.,cerca,normal,material);
 }
 if(cerca<antes)normal=vec3(c*normal.x-s*normal.z,normal.y,s*normal.x+c*normal.z);
}
vec3 habitacion_virtual(vec3 o,vec3 r,vec3 tam,float tipo,float semilla,sampler2D grano) {
 vec3 d=dir_segura(r);
 vec3 extremos=vec3(d.x>0.?tam.x:0.,d.y>0.?tam.y:0.,tam.z);
 vec3 t=(extremos-o)/d;
 float cerca=max(.002,min(t.x,min(t.y,t.z)));
 vec3 normal=t.x<t.y && t.x<t.z?vec3(-sign(d.x),0.,0.):t.y<t.z?vec3(0.,-sign(d.y),0.):vec3(0.,0.,-1.);
 // 0 paredes, 1 suelo, 2 techo, 3 madera, 4 metal, 5 tablero, 6 asiento.
 float mat=normal.y>.5?1.:normal.y<-.5?2.:0.;
 float W=tam.x,H=tam.y,D=tam.z;
 float bar_y=min(1.02,H*.40);
 bool cafe=tipo>2.;
 // Dos lámparas suspendidas: pequeña pantalla cálida y cable oscuro.
 if(cafe) {
  for(int j=0;j<2;j++) {
   float lx=W*(.28+float(j)*.44),lz=D*.58;
   mueble_virtual(o,d,vec3(lx-.018,H-.43,lz-.018),vec3(lx+.018,H,lz+.018),4.,cerca,normal,mat);
   mueble_virtual(o,d,vec3(lx-.16,H-.52,lz-.16),vec3(lx+.16,H-.43,lz+.16),7.,cerca,normal,mat);
  }
 }
 // Barra de madera al fondo y encimera cerámica.
 mueble_virtual(o,d,vec3(W*.10,0.,D*.74),vec3(W*.88,bar_y,D*.91),3.,cerca,normal,mat);
 mueble_virtual(o,d,vec3(W*.08,bar_y,D*.72),vec3(W*.90,bar_y+.10,D*.94),5.,cerca,normal,mat);
 // Estantería independiente en uno de los lados con varios travesaños.
 float est=(semilla>.5?W*.08:W*.78);
 for(int j=0;j<3;j++){
  float y=H*.25+float(j)*H*.22;
  mueble_virtual(o,d,vec3(est,y,D*.91),vec3(est+W*.15,y+.055,D*.99),3.,cerca,normal,mat);
 }
 if(cafe) {
  // Cuatro grupos de mobiliario, dos filas cuando caben. Una sala estrecha
  // tiene dos. El mobiliario completo sigue siendo una ilusión en el shader.
  for(int j=0;j<4;j++) {
   if(W<5.4 && j>=2)break;
   float col=float(j%2),fila=float(j/2);
   float x=W<5.4?W*.50:mix(W*.24,W*.76,col);
   float z=W<5.4?mix(D*.24,D*.54,col):mix(D*.23,D*.54,fila)+col*.15;
   vec2 c=vec2(x,z);
   // No probar las piezas individuales si no se mira hacia esta mesa.
   if(!grupo_visible(o,d,vec3(x-1.10,0.,z-.62),vec3(x+1.10,1.0,z+.62),cerca))continue;
   cilindro_virtual(o,d,c,.45,.73,.79,8.,cerca,normal,mat);
   cilindro_virtual(o,d,c,.065,.06,.73,4.,cerca,normal,mat);
   cilindro_virtual(o,d,c,.27,.005,.06,4.,cerca,normal,mat);
   // Un par de tazas olvidadas y sus platos.
   if(j%2==0) {
    vec2 taza=c+vec2(.17,.14);
    cilindro_virtual(o,d,taza,.095,.79,.808,9.,cerca,normal,mat);
    cilindro_virtual(o,d,taza,.043,.808,.878,9.,cerca,normal,mat);
   }
   float giro=.13*sin(float(j)*3.1+semilla*6.);
   silla_virtual(o,d,c+vec2(-.76,-.07),-1.5708+giro,cerca,normal,mat);
   silla_virtual(o,d,c+vec2(.80,.08),1.5708+giro,cerca,normal,mat);
  }
 } else {
  // Expositor bajo en un comercio; no copiar el mobiliario de la cafetería.
  mueble_virtual(o,d,vec3(W*.14,0.,D*.30),vec3(W*.39,.85,D*.53),3.,cerca,normal,mat);
  mueble_virtual(o,d,vec3(W*.12,.85,D*.28),vec3(W*.41,.91,D*.55),5.,cerca,normal,mat);
  // El atlas muestra una tienda de ropa: perchero y prendas con volumen.
  float rack=W*.68;
  float rz=D*.43;
  float alto=min(H*.78,1.76);
  mueble_virtual(o,d,vec3(rack-W*.20,alto,rz-.025),vec3(rack+W*.20,alto+.045,rz+.025),4.,cerca,normal,mat);
  for(int j=0;j<5;j++){
   float x=rack+W*(-.16+float(j)*.08);
   float anch=min(.19,W*.035);
   float largo=.48+float(j%3)*.10;
   mueble_virtual(o,d,vec3(x-anch,alto-largo,rz-.09),vec3(x+anch,alto-.12,rz+.09),10.+float(j%3),cerca,normal,mat);
  }
 }
 vec3 p=o+d*cerca;
 vec3 paleta=vec3(.31,.263,.20);
 float ruido=texture(grano,p.xz*.61+vec2(p.y*.271,semilla)).r;
 float veta=texture(grano,vec2(p.x+p.z,p.y)*vec2(.72,2.4)).g;
 float zocalo=step(.16,p.y);
 if(mat<.5) {
  paleta=mix(vec3(.12,.078,.045),mix(vec3(.39,.265,.15),vec3(.30,.29,.22),semilla),zocalo);
  paleta*=.75+.42*ruido;
  // Dos cuadros y una puerta cerrada en la pared del fondo.
  if(normal.z<-.5) {
   // Estante de botellas y vasos contra el fondo; patrón estable en metros.
   if(cafe && p.x>W*.32 && p.x<W*.89 && p.y>H*.29 && p.y<H*.57) {
    vec2 seccion=vec2(p.x*4.0,p.y*3.0);
    float caja=floor(seccion.x)+floor(seccion.y)*23.;
    float estilo=hash_interior(vec2(caja,semilla));
    vec2 c=fract(seccion);
    paleta=vec3(.10,.063,.036)*(.85+.3*ruido);
    if(c.y<.13)paleta=vec3(.30,.17,.078);
    if(c.y>.15 && c.y<.74 && abs(c.x-.5)<.29 && (c.y<.57 || abs(c.x-.5)<.12))
     paleta=mix(vec3(.10,.20,.095),vec3(.39,.16,.05),estilo)*(c.y>.40 && c.y<.52?1.35:.82);
   }
   vec2 cuadro=abs(vec2(p.x/W,p.y/H)-vec2(.56,.64));
   if(cuadro.x<.105 && cuadro.y<.105) {
    paleta=vec3(.07,.044,.027);
    if(cuadro.x<.09 && cuadro.y<.085)paleta=mix(vec3(.12,.18,.17),vec3(.37,.27,.15),ruido);
   }
   vec2 puerta=vec2(p.x/W,p.y/H);
   if(puerta.x>.12 && puerta.x<.26 && puerta.y<.72)paleta=vec3(.13,.085,.047)*(.8+.4*veta);
  }
 } else if(mat<1.5) {
  vec2 baldosa=p.xz*vec2(cafe?3.7:2.6,cafe?1.05:2.6);
  vec2 junta=min(fract(baldosa),1.-fract(baldosa));
  float borde=smoothstep(.018,.075,min(junta.x,junta.y));
  float alterna=mod(floor(baldosa.x)+floor(baldosa.y),2.);
  paleta=mix(vec3(.082,.069,.056),mix(vec3(.18,.13,.084),vec3(.25,.20,.14),alterna),borde)*(.8+.4*veta);
 } else if(mat<2.5) {
  paleta=vec3(.28,.28,.255)*(.75+.4*ruido);
  // Luminaria discreta del techo, visible al mirar hacia arriba.
  vec2 foco=abs(p.xz-vec2(W*.52,D*.52));
  if(foco.x<W*.11 && foco.y<.12) return vec3(.65,.39,.18)*(.6+.4*semilla);
 } else if(mat<3.5) {
  float panel=smoothstep(.025,.065,min(fract(p.x*2.7),1.-fract(p.x*2.7)));
  paleta=vec3(.32,.155,.067)*(.64+.60*veta)*mix(.65,1.,panel);
 } else if(mat<4.5) {
  paleta=vec3(.15,.16,.15);
 } else if(mat<5.5) {
  paleta=mix(vec3(.13,.081,.045),vec3(.28,.19,.12),ruido);
 } else if(mat<6.5) {
  paleta=mix(vec3(.22,.044,.024),vec3(.28,.11,.053),ruido);
 } else if(mat<7.5) {
  if(normal.y<-.5)return vec3(.82,.43,.12)*(.75+.25*semilla);
  paleta=vec3(.20,.13,.07);
 } else if(mat<8.5) {
  paleta=mix(vec3(.26,.13,.065),vec3(.46,.29,.15),veta);
  if(abs(normal.y)<.5)paleta*=.67;
 } else if(mat>9.5) {
  paleta=mat<10.5?vec3(.35,.28,.18):mat<11.5?vec3(.21,.10,.09):vec3(.15,.23,.26);
  paleta*=.75+.28*veta;
 } else {
  paleta=vec3(.63,.60,.49)*(.86+.14*ruido);
 }
 // Iluminación horneada analítica: un foco cálido al fondo y luz azul que
 // entra por el cristal, con reducción del ambiente en esquinas y muebles.
 vec3 luz_at=vec3(W*.52,H-.10,D*.52);
 vec3 l=luz_at-p;
 float distancia=length(l);
 float directa=max(.0,dot(normal,l/max(.01,distancia)));
 float rincon=min(min(p.x,W-p.x),min(p.y,H-p.y));
 float ambiente=.76+.24*smoothstep(0.,.20,rincon);
 float luz=.42+(.75*directa)/(1.+distancia*distancia*.24);
 vec3 calida=vec3(1.,.76,.48)*luz*(.78+.22*semilla);
 vec3 reflejo=vec3(.18,.25,.40)*(1.-smoothstep(.2,D,p.z));
 return paleta*(calida+reflejo)*ambiente;
}

// Habitaciones altas y huecos arquitectónicos: presupuesto fijo de cajas,
// sin recorrer la colección de mesas de los cafés. Los postigos quedan opacos.
vec3 estancia_urbana(vec3 o,vec3 r,vec3 tam,float tipo,float semilla,sampler2D grano) {
 vec3 d=dir_segura(r);
 vec3 t=(vec3(d.x>0.?tam.x:0.,d.y>0.?tam.y:0.,tam.z)-o)/d;
 float cerca=max(.002,min(t.x,min(t.y,t.z)));
 vec3 normal=t.x<t.y && t.x<t.z?vec3(-sign(d.x),0.,0.):t.y<t.z?vec3(0.,-sign(d.y),0.):vec3(0.,0.,-1.);
 float mat=normal.y>.5?1.:normal.y<-.5?2.:0.;
 float W=tam.x,H=tam.y,D=tam.z;
 bool vivienda=tipo==3.;
 bool oficina=tipo==4.;
 if(vivienda) {
  // Cómoda, superficie de madera y cortina corrida a un lado.
  float lado=semilla>.5?.06:.62;
  mueble_virtual(o,d,vec3(W*lado,0.,D*.63),vec3(W*min(.96,lado+.31),H*.30,D*.89),3.,cerca,normal,mat);
  mueble_virtual(o,d,vec3(W*lado,H*.30,D*.61),vec3(W*min(.98,lado+.34),H*.33,D*.92),3.,cerca,normal,mat);
  float izq=semilla>.5?.00:.80;
  mueble_virtual(o,d,vec3(W*izq,0.,.16),vec3(W*(izq+.20),H,.25),4.,cerca,normal,mat);
 }else if(oficina) {
  // Mesa de trabajo con monitor y archivador.
  mueble_virtual(o,d,vec3(W*.16,H*.26,D*.42),vec3(W*.78,H*.30,D*.70),3.,cerca,normal,mat);
  mueble_virtual(o,d,vec3(W*.56,H*.30,D*.58),vec3(W*.74,H*.49,D*.62),5.,cerca,normal,mat);
  mueble_virtual(o,d,vec3(W*.81,0.,D*.73),vec3(W*.97,H*.76,D*.95),3.,cerca,normal,mat);
 }
 vec3 p=o+d*cerca;
 float ruido=texture(grano,p.xz*.67+vec2(p.y*.35,semilla)).r;
 vec3 paleta=vec3(.20,.17,.13);
 if(mat<.5) {
  paleta=mix(vec3(.20,.17,.13),vec3(.37,.32,.25),semilla);
  if(p.y<.14)paleta*=.48;
  if(normal.z<-.5 && vivienda && abs(p.x/W-.48)<.15 && abs(p.y/H-.66)<.13)paleta=vec3(.105,.077,.045);
  if(normal.z<-.5 && oficina && abs(p.x/W-.49)<.26 && abs(p.y/H-.68)<.09)paleta=vec3(.12,.14,.15);
 }else if(mat<1.5){
  vec2 baldosa=p.xz*2.7;
  vec2 junta=min(fract(baldosa),1.-fract(baldosa));
  paleta=vec3(.18,.15,.12)*mix(.45,1.,smoothstep(.015,.05,min(junta.x,junta.y)));
 }else if(mat<2.5){
  paleta=vec3(.30,.28,.24);
  vec2 plafon=abs(p.xz-vec2(W*.52,D*.55));
  if((vivienda || oficina) && semilla>.61 && plafon.x<min(.42,W*.20) && plafon.y<.14)
   return oficina?vec3(.77,.85,.82):vec3(.95,.60,.29);
 }
 else if(mat<3.5)paleta=vec3(.19,.12,.065);
 else if(mat<4.5)paleta=vec3(.26,.22,.19)*(.65+.35*sin(p.x*42.));
 else paleta=vec3(.045,.054,.06);
 if(tipo==5. || tipo==7.)paleta=vec3(.21,.17,.135)*(1.-.24*step(.5,fract(p.y*3.)));
 float frente=1.-smoothstep(.0,D,p.z);
 float luz=semilla>.61?2.10:.20;
 if(oficina)luz=semilla>.76?1.22:.21;
 if(tipo==5. || tipo==7.)luz=.18;
 vec3 lamp=vec3(W*.52,H-.07,D*.55)-p;
 float directa=max(0.,dot(normal,normalize(lamp)))/(1.+dot(lamp,lamp)*.36);
 float borde=min(min(p.x,W-p.x),min(p.y,H-p.y));
 float sombra=mix(.52,1.,smoothstep(0.,.20,borde));
 vec3 iluminacion=vec3(.71,.91,1.3)*(.17+.14*frente)+vec3(1.,.61,.34)*luz*(.36+directa);
 if(oficina)iluminacion=vec3(.60,.78,.96)*(.20+.18*frente)+vec3(.92,.97,.85)*luz*(.34+directa);
 return paleta*iluminacion*sombra*(.72+.38*ruido);
}
