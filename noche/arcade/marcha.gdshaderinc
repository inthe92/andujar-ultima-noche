// Articula el dibujo de marcha de los demonios que sólo tienen uno. No crea ni
// mezcla píxeles: decide qué píxel del original se ve en cada punto. Todo son
// contracciones, así que nada se sale de su recorte.
// marcha: fase, cantidad (0..1), eje de los pies y cadera (0 arriba, 1 suelo).
// porte: tipo, recorrido y anchura desde el eje, en altos de dibujo.
instance uniform vec4 marcha=vec4(0.);
instance uniform vec4 porte=vec4(0.);
vec2 articular(vec2 uv,vec4 region,vec2 tam){
 if(marcha.y<=.001||porte.x<.5)return uv;
 vec2 q=(uv-region.xy)/region.zw;
 float aspecto=region.z*tam.x/max(region.w*tam.y,.001);
 float dx=(q.x-marcha.z)*aspecto;
 float baja=clamp((q.y-marcha.w)/(1.-marcha.w),0.,1.);
 float a=porte.y*marcha.y;
 // Lo que cuelga más allá del cuerpo (cirios, faroles) no se deforma.
 float dentro=1.-smoothstep(porte.z*.86,porte.z*1.14,abs(dx));
 float izq=max(0.,sin(marcha.x)),der=max(0.,-sin(marcha.x));
 if(porte.x<1.5){ // Piernas de frente: sube una y luego la otra.
  float l=a*dentro*mix(izq,der,smoothstep(-.02,.02,dx));
  q.y+=(q.y-marcha.w)*step(marcha.w,q.y)*l/(1.-l);
 }else if(porte.x<2.5){ // De perfil: la zancada se cierra y se abre.
  float s=sin(marcha.x);
  q.x+=dx/aspecto*baja*s*s*a*dentro;
 }else if(porte.x<3.5){ // Túnica: el bajo se balancea con cada paso.
  q.x+=sin(marcha.x)*baja*baja*a*dentro/aspecto;
  float l=a*.8*dentro*mix(izq,der,smoothstep(-.05,.05,dx));
  q.y+=(q.y-marcha.w)*step(marcha.w,q.y)*l/(1.-l);
 }else if(porte.x<4.5){ // Muchas patas: se levantan por turnos.
  float l=a*dentro*max(0.,sin(marcha.x+dx*19.));
  q.y+=(q.y-marcha.w)*step(marcha.w,q.y)*l/(1.-l);
 }else{ // Alas: baten desde el hombro hacia la punta.
  float punta=smoothstep(porte.z*.30,porte.z,abs(dx));
  q.y-=a*punta*(.5-.5*cos(marcha.x))*(1.-smoothstep(.22,.62,q.y));
 }
 return region.xy+q*region.zw;
}
bool fuera_recorte(vec2 uv,vec4 region){
 return any(lessThan(uv,region.xy))||any(greaterThan(uv,region.xy+region.zw));
}
