shader_type spatial;
// Una sola superficie para todo el Centro, con volumen integrado dentro de una
// capa baja del mundo. El depth buffer recorta la niebla frente a la geometría.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, blend_mix;
uniform sampler2D profundidad : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D nubes : filter_linear_mipmap, repeat_enable;
uniform sampler2D calor : filter_linear, repeat_disable;
uniform float densidad : hint_range(0., .5) = .20;
uniform float altura : hint_range(.3, 1.8) = 1.17;
uniform float velocidad : hint_range(0., 1.) = .34;
uniform int pasos : hint_range(4, 8) = 6;
uniform float alcance : hint_range(10., 50.) = 35.;
uniform vec3 tono : source_color = vec3(.36,.44,.51);

void vertex() {
 // Forward+ usa profundidad invertida y el plano queda delante de la cámara.
 POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float nube(vec3 p) {
 // Escalas no uniformes: lenguas de bruma estiradas por el movimiento del aire.
 vec2 viento=vec2(.91,.42)*TIME*velocidad;
 vec2 q=p.xz-viento;
 float bancos=texture(nubes,q*.095).r;
 float filamentos=texture(nubes,(q+vec2(bancos*1.6,p.y*1.1))*vec2(.14,.37)-vec2(TIME*.019,TIME*.013)).g;
 float patron=smoothstep(.38,.62,bancos*.58+filamentos*.42);
 // El borde superior cambia en el espacio, pero nunca sube como una pared.
 float cresta=altura*(.50+.50*patron);
 float vertical=smoothstep(.015,.105,p.y)*(1.-smoothstep(cresta*.56,cresta,p.y));
 return patron*vertical;
}

void fragment() {
 float depth=texture(profundidad,SCREEN_UV).r;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 vec3 ndc=vec3(SCREEN_UV,depth)*2.-1.;
 #else
 vec3 ndc=vec3(SCREEN_UV*2.-1.,depth);
 #endif
 vec4 v=INV_PROJECTION_MATRIX*vec4(ndc,1.);
 v.xyz/=v.w;
 vec3 fin=(INV_VIEW_MATRIX*vec4(v.xyz,1.)).xyz;
 vec3 ojo=CAMERA_POSITION_WORLD;
 vec3 ray=normalize(fin-ojo);
 float limite=min(length(fin-ojo),alcance);
 float dy=ray.y;
 if (abs(dy)<.0001 || densidad <= .001) discard;
 float a=(.025-ojo.y)/dy;
 float b=(altura-ojo.y)/dy;
 float ini=max(min(a,b),.25);
 float end=min(max(a,b),limite-.025);
 if(end<=ini)discard;
 float ds=(end-ini)/float(pasos);
 // Dither espacial leve: rompe los escalones de integración sin parpadeos.
 float jitter=fract(sin(dot(floor(FRAGCOORD.xy/2.),vec2(12.9898,78.233)))*43758.5453)*.18+.41;
 vec3 rgb=vec3(0.);
 float trans=1.;
 for(int i=0;i<8;i++){
  if(i>=pasos)break;
  float t=ini+(float(i)+jitter)*ds;
  vec3 p=ojo+ray*t;
  float pattern=nube(p);
  float density=pattern*densidad*smoothstep(.45,1.9,t)*(1.-smoothstep(alcance*.73,alcance,t));
  float alpha=1.-exp(-density*ds);
  // Aprovecha la textura de iluminación de las farolas, hogueras y faros.
  float warm=texture(calor,(p.xz+vec2(60.5,256.5))/768.).r;
  vec3 color=tono*(.74+.26*pattern)+vec3(.37,.16,.045)*warm;
  rgb+=trans*alpha*color;
  trans*=1.-alpha;
  if(trans<.26)break;
 }
 // Limitar la opacidad total: seguir leyendo a los pies de los NPC y los coches.
 float alpha=1.-trans;
 if(alpha<.005)discard;
 ALBEDO=rgb/max(alpha,.001);
 ALPHA=min(alpha,.63);
}
