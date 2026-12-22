shader_type spatial;
// Ray-marched participating medium inside a real 3D box. No billboard.
// Depth is clipped against opaque scene geometry, including the inside of a building.
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, blend_mix;

uniform sampler3D turbulencia : filter_linear, repeat_enable;
uniform sampler2D profundidad : hint_depth_texture, filter_nearest, repeat_disable;
uniform float intensidad : hint_range(0.0, 3.0) = 1.65;
uniform float humo : hint_range(0.0, 1.0) = 0.62;
uniform float velocidad : hint_range(0.1, 3.0) = 1.0;
uniform int pasos : hint_range(8, 24) = 16;
varying vec3 punto_caja;

void vertex() {
 punto_caja = VERTEX;
}

void fragment() {
 mat4 a_local = inverse(MODEL_MATRIX);
 vec3 ojo = (a_local * vec4(INV_VIEW_MATRIX[3].xyz, 1.0)).xyz;
 vec3 dir = normalize(punto_caja - ojo);
 // Las vistas ortogonales del editor tienen rayos paralelos, no salen del ojo.
 if (abs(PROJECTION_MATRIX[3].w) > .5) {
  dir = normalize((a_local * vec4(-INV_VIEW_MATRIX[2].xyz,0.0)).xyz);
  ojo = punto_caja - dir * 4.0;
 }
 // Slab intersection with the unit box; valid both outside and inside the fire.
 vec3 divisor = vec3(abs(dir.x)<0.00001 ? 0.00001 : dir.x, abs(dir.y)<0.00001 ? 0.00001 : dir.y, abs(dir.z)<0.00001 ? 0.00001 : dir.z);
 vec3 a = (vec3(-.5) - ojo) / divisor;
 vec3 b = (vec3(.5) - ojo) / divisor;
 vec3 entrada = min(a,b);
 vec3 salida = max(a,b);
 float inicio = max(0.0,max(entrada.x,max(entrada.y,entrada.z)));
 float fin = min(salida.x,min(salida.y,salida.z));
 // Reverse-Z reconstruction (Vulkan/Metal and Compatibility use different NDC Z).
 float depth = texture(profundidad, SCREEN_UV).r;
 if (depth > 0.000001) {
  #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
   vec3 ndc = vec3(SCREEN_UV,depth)*2.0-1.0;
  #else
   vec3 ndc = vec3(SCREEN_UV*2.0-1.0,depth);
  #endif
  vec4 view_at = INV_PROJECTION_MATRIX * vec4(ndc,1.0);
  if (abs(view_at.w)>0.000001) {
   vec4 local_at = a_local * INV_VIEW_MATRIX * vec4(view_at.xyz/view_at.w,1.0);
   fin = min(fin,dot(local_at.xyz-ojo,dir));
  }
 }
 if (fin<=inicio) discard;
 float dt=(fin-inicio)/float(pasos);
 float phase=dot(MODEL_MATRIX[3].xz,vec2(.073,.041));
 float t=floor(TIME*24.0)/24.0*velocidad+phase;
 vec4 acumulado=vec4(0.0);
 // At most 24 samples; every sample is truly evaluated in the 3D volume.
 for (int i=0;i<24;i++) {
  if (i>=pasos || acumulado.a>.985) break;
  vec3 p=ojo+dir*(inicio+(float(i)+.5)*dt);
  float y=p.y+.5;
  // Advección ascendente: estructuras grandes, pliegues y filamentos.
  float grande=texture(turbulencia,p*vec3(3.0,2.1,3.0)+vec3(phase,-t*.54,phase*.63)).r;
  float detalle=texture(turbulencia,p*vec3(7.5,4.2,7.5)+vec3(0.,-t*.96,phase)).r;
  float fino=texture(turbulencia,p*vec3(13.0,6.8,13.0)+vec3(phase,-t*1.35,0.)).r;
  // Tres zonas de combustión distintas, cada lengua se estira y se corta
  // a distinta altura. No es un cono de densidad uniforme.
  float campo=-2.;
  for(int j=0;j<3;j++){
   float k=float(j);
   float ang=k*2.0944+phase;
   float pulso=sin(t*3.7+k*2.8+grande*2.0);
   float alto=.37+.21*pulso+.08*sin(t*5.2+k*4.0);
   float h=clamp(y/max(alto,.12),0.,1.2);
   vec2 pie=vec2(cos(ang),sin(ang))*.19;
   vec2 curva=vec2(sin(t*3.2+h*6.2+k*2.2),cos(t*2.5+h*8.0+k*2.6))*.10*h;
   vec2 q=p.xz-pie*(1.-.22*h)-curva-(vec2(grande,detalle)-.5)*(.07+.20*h);
   float radio=(.115+.018*sin(k*7.0))*(1.-smoothstep(.0,1.05,h));
   float lengua=radio-length(q)+(detalle-.5)*(.075+.13*h)-(fino-.5)*.018;
   lengua=min(lengua,(alto-y)*.65);
   campo=max(campo,lengua);
  }
  // Una franja de combustión viva, bordes definidos y huecos oscuros.
  float base=smoothstep(.0,.024,y);
  float llama=smoothstep(-.014,.016,campo)*base;
  float corona=smoothstep(-.045,-.008,campo)*(1.-smoothstep(-.004,.032,campo))*base;
  float caliente=clamp(.24+campo*5.5+(.50-y)*.9+(fino-.5)*.50,0.,1.);
  vec3 color=mix(vec3(.64,.038,.004),vec3(1.40,.23,.012),smoothstep(.08,.50,caliente));
  color=mix(color,vec3(2.10,.88,.12),smoothstep(.40,.79,caliente));
  color=mix(color,vec3(2.6,1.85,.64),smoothstep(.78,.97,caliente))*intensidad;
  // Humo oscuro, turbulento, disperso hacia arriba; no brillo naranja en la copa.
  vec2 viento=vec2(.13*y*y,(grande-.5)*y*.32);
  float radio_humo=length(p.xz-viento);
  float nube=exp(-radio_humo*radio_humo/(.021+.075*y))*smoothstep(.14,.43,y)*(1.-smoothstep(.83,1.,y));
  nube*=humo*smoothstep(.30,.70,grande*.65+detalle*.35)*.95;
  float brasa=smoothstep(.84,.97,fino)*smoothstep(.12,.25,y)*(1.-smoothstep(.68,.87,y))*(1.-smoothstep(.12,.34,length(p.xz)))*.07;
  float borde=1.-smoothstep(.40,.50,max(abs(p.x),abs(p.z)));
  float llama_d=llama*8.5;
  float corona_d=corona*2.6;
  float humo_d=nube*3.6;
  float brasa_d=brasa*2.0;
  float densidad=(llama_d+corona_d+humo_d+brasa_d)*borde;
  vec3 hollin=mix(vec3(.076,.077,.086),vec3(.21,.105,.047),(1.-smoothstep(.24,.57,y))*.72);
  vec3 emitido=(color*llama_d+vec3(.89,.095,.006)*intensidad*corona_d+hollin*humo_d+vec3(2.1,.62,.045)*intensidad*brasa_d)/max(llama_d+corona_d+humo_d+brasa_d,.001);
  float alfa=1.0-exp(-densidad*dt);
  acumulado.rgb+=(1.0-acumulado.a)*emitido*alfa;
  acumulado.a+=(1.0-acumulado.a)*alfa;
 }
 if (acumulado.a<.012) discard;
 ALBEDO=acumulado.rgb/max(acumulado.a,.001);
 ALPHA=acumulado.a;
}
