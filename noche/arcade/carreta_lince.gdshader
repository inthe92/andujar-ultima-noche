shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// luz() enciende ventanas en lo azulado que pase de 2,4 m; aquí no hay casas.
vec3 luz_fria(vec3 c,vec3 p,vec3 desde){vec3 s=vec3(0.,max(0.,p.y-2.3),0.);return luz(c,p-s,desde-s,false);}
// Lince con alas de cuervo, siempre de cara a quien mira. Se deshace por los bordes del
// cuadro, donde la lámina corta el humo y las cadenas, y entero según "queda".
uniform sampler2D lamina:source_color,filter_linear_mipmap,repeat_disable;
uniform vec2 cuadro=vec2(0.);
uniform bool espejo=false;
uniform float fuerza=1.;
uniform float queda=1.;
void vertex(){
 vec3 c=MODEL_MATRIX[3].xyz;vec3 v=normalize(vec3(CAMERA_POSITION_WORLD.x-c.x,0.,CAMERA_POSITION_WORLD.z-c.z));
 mat4 m=mat4(vec4(cross(vec3(0.,1.,0.),v),0.),vec4(0.,1.,0.,0.),vec4(v,0.),vec4(c,1.));
 // El cuerpo no está en el centro del cuadro, y las patas pisan algo más arriba de su borde.
 VERTEX.x+=espejo?-.11:.11;VERTEX.y-=.28;
 MODELVIEW_MATRIX=VIEW_MATRIX*m;world=(m*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 q=UV;if(espejo)q.x=1.-q.x;
 vec4 t=texture(lamina,(cuadro+clamp(q,.002,.998))/vec2(3.,2.));
 float borde=smoothstep(0.,.17,1.-q.x)*smoothstep(0.,.15,1.-q.y);
 float grano=fract(52.98*fract(dot(floor(q*vec2(200.,168.)),vec2(.0671,.00584))));
 if(t.a*borde*queda<.06+.9*grano*(t.a>.8&&borde>.97&&queda>.97?0.:1.))discard;
 vec3 c=t.rgb;float alma=smoothstep(.10,.34,min(c.g,c.b)-c.r);
 if(OUTPUT_IS_SRGB)c=c*1.12+.012;
 // Luz propia y fría: el fuego apenas lo tiñe.
 vec3 l=luz_fria(c,world,CAMERA_POSITION_WORLD);l=mix(l,vec3(dot(l,vec3(.33)))*vec3(.62,1.02,1.),.72)*.55+c*vec3(.62,.98,.94)*(.55+.30*fuerza);
 ALBEDO=mix(l,t.rgb*(1.05+.30*sin(TIME*2.3+q.y*6.))*(.45+.6*fuerza),alma);
}
