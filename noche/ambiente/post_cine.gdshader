shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Una lectura de pantalla. No hay desenfoque, aberración cromática ni
// reducción de resolución obligatoria. Los textos del HUD se dibujan encima.
uniform sampler2D escena : hint_screen_texture, filter_nearest, repeat_disable;
uniform float intensidad : hint_range(0.,1.) = 1.;
uniform float vineta : hint_range(0.,.20) = .085;
uniform float grano : hint_range(0.,.035) = .010;
uniform float dither_ps1 : hint_range(0.,1.) = 0.;
// Bayer 4x4 en píxeles de pantalla (estático, no parpadea).
float bayer(vec2 pix) {
 vec2 v=mod(floor(pix),4.);
 float x=v.x; float y=v.y;
 float a=mod(x,2.); float b=mod(y,2.);
 float c=floor(x*.5); float d=floor(y*.5);
 return ((a==b ? a*3. : (a==1. ? 2. : 1.))*4.
   +(c==d ? c*3. : (c==1. ? 2. : 1.))+.5)/16.-.5;
}
float ruido(vec2 x) {
 return fract(sin(dot(x,vec2(12.9898,78.233)))*43758.5453);
}
void fragment() {
 vec2 uv=SCREEN_UV;
 vec3 original=texture(escena,uv).rgb;
 // Se respeta el margen de luces HDR, sin recortar altas luces >1.
 vec3 c=max(original,vec3(0.));
 float l=dot(c,vec3(.2126,.7152,.0722));
 float medios=smoothstep(.018,.13,l)*(1.-smoothstep(.48,.90,l));
 // Un hombro de contraste muy moderado: no aplasta los negros ni la niebla.
 float curva=l+(.16*(l-.24))*medios;
 c*=max(.72,(curva+.008)/(l+.008));
 float sombra=(1.-smoothstep(.10,.43,l))*smoothstep(.025,.15,l);
 float calido=smoothstep(.014,.22,original.r-original.b)*smoothstep(.15,.55,l);
 c+=vec3(-.011,.008,.012)*sombra+vec3(.038,.013,-.016)*calido;
 // Protección de negros y lámparas: el borde no debe ocultar enemigos.
 vec2 borde=(uv-.5)*2.;
 float radial=dot(borde,borde)*.5;
 float oscurecer=vineta*smoothstep(.22,1.,radial)*(1.-.55*smoothstep(.65,1.3,l));
 c*=1.-oscurecer;
 vec2 pix=floor(uv/SCREEN_PIXEL_SIZE);
 float aleatorio=ruido(pix+vec2(floor(TIME*12.)*23.,floor(TIME*12.)*11.))-.5;
 float mascara=smoothstep(.02,.12,l)*(1.-smoothstep(.63,1.3,l));
 c+=aleatorio*grano*mascara;
 // Emulación opcional de cuantización de color 5 bpc, con dithering.
 // No cuantizamos el brillo HDR por encima del rango de pantalla.
 if (dither_ps1>.001) {
  vec3 limitado=clamp(c,0.,1.);
  vec3 cuantizado=floor(limitado*31.+.5+bayer(pix))/31.;
  c=mix(c,clamp(cuantizado,0.,1.)+max(c-vec3(1.),vec3(0.)),dither_ps1);
 }
 COLOR=vec4(max(mix(original,c,intensidad),vec3(0.)),1.);
}
