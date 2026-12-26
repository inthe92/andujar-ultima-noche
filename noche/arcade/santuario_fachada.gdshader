shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// Fachadas dibujadas. Lo que en la lámina ya está encendido (rendijas, ventanas
// de la casa quemada) da luz propia; por detrás se ve el sillar liso.
uniform sampler2D lamina:source_color,filter_nearest_mipmap_anisotropic,repeat_disable;
uniform sampler2D sillares:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform bool trasera=false;
uniform float corte=.5;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 t=texture(lamina,UV);
 if(t.a<corte)discard;
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 n=dot(n,CAMERA_POSITION_WORLD-world)<0.?-n:n;
 vec3 c=(trasera?texture(sillares,UV2/4.6).rgb*.82:t.rgb)*vec3(1.16,1.02,.86);
 float luna=.74+.66*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
 vec3 l=luz(c,world,CAMERA_POSITION_WORLD,false)*luna+c*vec3(.24,.12,.07);
 if(!trasera){
  float brasa=smoothstep(.30,.62,c.r-max(c.g,c.b)*1.25);
  brasa=max(brasa,smoothstep(.72,.95,t.r)*smoothstep(.12,.4,t.r-t.b)); // velas y llamas
  l+=c*vec3(1.5,.62,.4)*brasa*(.8+.2*sin(TIME*3.+world.z+world.x));
 }
 ALBEDO=l;
}
