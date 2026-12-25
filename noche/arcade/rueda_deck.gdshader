shader_type canvas_item;
render_mode unshaded;
// Fondo de la rueda: el centro se desenfoca y se apaga; el HUD del borde se lee.
uniform sampler2D escena : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float abre = 1.0;
void fragment() {
 vec2 c=(SCREEN_UV-0.5)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.0);
 float m=smoothstep(0.98,0.30,length(c))*abre;
 float borde=smoothstep(0.085,0.20,SCREEN_UV.y)*smoothstep(0.83,0.72,SCREEN_UV.y);
 borde=max(borde,smoothstep(0.62,0.42,abs(c.x)*1.9)*smoothstep(0.085,0.20,SCREEN_UV.y));
 vec3 v=textureLod(escena,SCREEN_UV,2.6*m*borde).rgb;
 float l=dot(v,vec3(0.2126,0.7152,0.0722));
 v=mix(v,vec3(l)*vec3(1.06,0.88,0.80),0.62*abre);
 COLOR=vec4(v*mix(1.0,0.46,m*borde+0.35*abre*(1.0-m*borde)),1.0);
}
