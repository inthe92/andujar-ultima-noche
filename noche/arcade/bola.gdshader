shader_type spatial;
render_mode unshaded;
// Bola que rebota: hierro al rojo, con el borde oscuro y un brillo arriba.
void fragment(){
 float cara=clamp(dot(NORMAL,VIEW),0.,1.);
 vec3 c=COLOR.rgb*mix(.16,1.05,smoothstep(.15,.95,cara));
 float brillo=smoothstep(.93,.98,dot(NORMAL,normalize(VIEW+(VIEW_MATRIX*vec4(-.3,.8,0.,0.)).xyz)));
 ALBEDO=c+vec3(1.,.92,.75)*brillo*.8;
}
