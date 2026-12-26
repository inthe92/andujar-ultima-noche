shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/arcade/glifos.gdshaderinc"
// Lo dibujado por Sebastián: rueda, cañón, estelas y sudario. Lo verde azulado de la
// lámina da luz propia. UV2.y: cuánto lo mueve el aire (sólo el sudario).
uniform sampler2D lamina:source_color,filter_nearest_mipmap,repeat_disable;
uniform sampler2D lino:source_color,filter_linear_mipmap,repeat_enable;
uniform vec4 pano=vec4(0.,0.,1.,1.); // sitio del sudario en la hoja
uniform vec3 frio:source_color=vec3(.56,1.,.90);
uniform float fuerza=1.;
uniform float abre=0.; // conduciendo, el sudario se deshace para dejar ver
varying vec3 loc;
varying vec3 ojo;
varying float aire;
void vertex(){
 loc=VERTEX;aire=UV2.y;float t=TIME*1.3;ojo=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
 VERTEX.z+=UV2.y*(.10*sin(t+VERTEX.x*2.6+VERTEX.y*1.7)+.05*sin(t*2.1+VERTEX.x*5.));
 VERTEX.x-=UV2.y*.09*(1.+sin(t*.8+VERTEX.y*2.3));
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec4 t=texture(lamina,UV);if(t.a<.42)discard;
 float roto=aire>.001?abre*1.12-fract(52.98*fract(dot(floor(UV*300.),vec2(.0671,.00584)))):-1.;if(roto>0.)discard;
 vec3 c=t.rgb;float letra=0.;
 float late=.72+.28*sin(TIME*1.7+loc.x*2.+loc.y*3.);
 float alma=smoothstep(.04,.24,min(c.g,c.b)-c.r*1.15);
 if(aire>.001&&t.a>.8&&abs(ojo.z)<abs(loc.z)+.15&&ojo.y<loc.y+1.){
  // Por dentro, el lino con su rostro y el verso bordado.
  vec2 q=(UV-pano.xy)/pano.zw;c=mix(c,texture(lino,q).rgb,.75*(1.-alma));
  vec2 e=vec2(-sign(loc.z)*loc.x,-loc.y);letra=glifo(floor(e*110.)/110./vec2(.20,.27))*step(.18,q.y)*step(q.y,.52);
 }
 if(OUTPUT_IS_SRGB)c=c*1.1+.01;
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));n=dot(n,CAMERA_POSITION_WORLD-world)<0.?-n:n;
 float luna=.62+.60*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
 float tela=aire>.001?.55:.85;
 vec3 l=(luz(c,world,CAMERA_POSITION_WORLD,false)*luna+c*.55)*tela+c*frio*.18*fuerza;
 l=mix(l,t.rgb*(.55+.75*late)*fuerza+t.rgb*.15,alma);
 ALBEDO=mix(l,frio*late,letra*.55*clamp(fuerza,0.,1.));
}
