shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Último pase de la edición nativa, por debajo del HUD: los textos no se tocan.
uniform sampler2D escena : hint_screen_texture, filter_linear, repeat_disable;
uniform float fuerza = 1.0;
uniform float golpe = 0.0; // daño o explosión cercana: separa los colores del borde
uniform float prisa = 0.0; // esquiva, impulso o caída: líneas hacia el centro
uniform float nitidez = 0.18;
uniform float contraste = 0.0; // curva en S: negros con cuerpo y fuego vivo
uniform float grano = 0.012;
uniform float vineta = 0.20;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 c=uv-0.5;
 float borde=dot(c,c)*2.0;
 vec3 o=textureLod(escena,uv,0.0).rgb;
 vec3 v=o;
 if(golpe>0.002){
  vec2 s=c*borde*golpe*0.055;
  v.r=textureLod(escena,uv-s,0.0).r;
  v.b=textureLod(escena,uv+s,0.0).b;
 }
 if(prisa>0.002){
  vec3 m=v;
  for(int i=1;i<6;i++)m+=textureLod(escena,uv-c*float(i)*0.013*prisa*smoothstep(0.02,0.42,borde),0.0).rgb;
  v=m/6.0;
 }else if(nitidez>0.001){
  // Realce suave: compensa el reescalado 3D sin inventar contorno.
  vec2 p=SCREEN_PIXEL_SIZE;
  vec3 b=textureLod(escena,uv+vec2(p.x,0.0),0.0).rgb+textureLod(escena,uv-vec2(p.x,0.0),0.0).rgb+textureLod(escena,uv+vec2(0.0,p.y),0.0).rgb+textureLod(escena,uv-vec2(0.0,p.y),0.0).rgb;
  v+=clamp((v-b*0.25)*nitidez,-0.05,0.05);
 }
 float l=dot(v,vec3(0.2126,0.7152,0.0722));
 // Sombras frías y luces cálidas, con los negros protegidos para que se lea al demonio.
 v+=vec3(-0.010,0.001,0.016)*(1.0-smoothstep(0.05,0.36,l))*smoothstep(0.012,0.09,l);
 v+=vec3(0.030,0.010,-0.018)*smoothstep(0.30,0.85,l);
 v=mix(vec3(l),v,1.07+contraste*0.25);
 vec3 s_=clamp(v,0.0,1.0);
 v=mix(v,s_*s_*(3.0-2.0*s_),contraste);
 v*=1.0-vineta*smoothstep(0.12,0.62,borde);
 float r=fract(sin(dot(floor(FRAGCOORD.xy)+floor(TIME*24.0)*vec2(17.0,31.0),vec2(12.9898,78.233)))*43758.5453)-0.5;
 v+=r*grano*smoothstep(0.01,0.10,l);
 COLOR=vec4(max(mix(o,v,fuerza),vec3(0.0)),1.0);
}
