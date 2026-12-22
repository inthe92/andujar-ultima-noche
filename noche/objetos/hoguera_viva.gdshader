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
  vec3 ruido_base=p*vec3(3.5,2.4,3.5)+vec3(phase,-t*.58,phase*.63);
  float grande=texture(turbulencia,ruido_base).r;
  float detalle=texture(turbulencia,p*vec3(7.5,5.0,7.5)+vec3(0.0,-t*.92,phase)).r;
  float n=mix(grande,detalle,.32);
  vec2 giro=vec2(sin(t*2.1+y*7.0),cos(t*1.6+y*9.0))*y*.075;
  vec2 q=p.xz-giro;
  q+=(vec2(grande,detalle)-.5)*y*.18;
  float radio=.36*(1.0-smoothstep(.03,.78,y));
  float centro=radio-length(q)+(n-.5)*(.19+.26*y);
  float llama=smoothstep(-.044,.045,centro)*smoothstep(.0,.035,y)*(1.0-smoothstep(.68,.86,y));
  float caliente=clamp(centro*3.5+(1.0-y)*.17+(detalle-.5)*.24,0.0,1.0);
  // Incandescent core rather than a uniform orange fog.
  vec3 color=mix(vec3(.58,.045,.009),vec3(1.3,.28,.018),smoothstep(.0,.32,caliente));
  color=mix(color,vec3(1.95,.80,.095),smoothstep(.28,.65,caliente));
  color=mix(color,vec3(2.45,1.7,.64),smoothstep(.60,.97,caliente))*intensidad;
  vec2 viento=vec2(.13*y*y,(grande-.5)*y*.27);
  float radio_humo=length(p.xz-viento);
  float nube=exp(-radio_humo*radio_humo/(.026+.066*y))*smoothstep(.24,.54,y)*(1.0-smoothstep(.79,1.0,y));
  nube*=humo*smoothstep(.32,.74,n)*.30;
  float brasa=smoothstep(.81,.94,detalle)*smoothstep(.22,.38,y)*(1.0-smoothstep(.60,.86,y))*(1.0-smoothstep(.11,.34,length(q)))*.40;
  float borde=1.0-smoothstep(.42,.50,max(abs(p.x),abs(p.z)));
  float densidad=(llama*7.0+nube*2.8+brasa*4.0)*borde;
  vec3 hollin=mix(vec3(.055,.058,.068),vec3(.19,.109,.055),(1.0-smoothstep(.38,.82,y))*.72);
  vec3 emitido=(color*llama*7.0+hollin*nube*2.8+vec3(2.1,.62,.045)*intensidad*brasa*4.0)/max(densidad/max(borde,.001),.001);
  float alfa=1.0-exp(-densidad*dt);
  acumulado.rgb+=(1.0-acumulado.a)*emitido*alfa;
  acumulado.a+=(1.0-acumulado.a)*alfa;
 }
 if (acumulado.a<.012) discard;
 ALBEDO=acumulado.rgb/max(acumulado.a,.001);
 ALPHA=acumulado.a;
}
