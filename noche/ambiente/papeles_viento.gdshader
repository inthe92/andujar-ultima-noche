shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/ambiente/brisa_urbana.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform float viento : hint_range(0.,1.)=1.;
void vertex(){
 vec3 centro=vec3(UV2.x,VERTEX.y,UV2.y);
 float fase=dot(UV2,vec2(.51,.28));
 float cerca=1.-smoothstep(18.,34.,distance(CAMERA_POSITION_WORLD,centro));
 float onda=pow(.5+.5*sin(TIME*.83+fase),4.);
 vec3 desplaz=brisa_urbana(centro,TIME)*vec3(.43,.0,.43);
 VERTEX.xz+=desplaz.xz*viento*cerca;
 VERTEX.y+=(.12*onda+.022*sin(TIME*9.+UV.x*5.+fase)*onda)*viento*cerca;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec4 g=texture(grano,UV*3.1);
 float columnas=step(.16,fract(UV.x*2.0))*step(.20,fract(UV.y*10.0));
 float tinta=step(.16,UV.x)*step(UV.x,.87)*step(.18,UV.y)*step(UV.y,.82)*columnas;
 vec3 c=COLOR.rgb*(.82+.24*g.r);
 c=mix(c,c*.38,tinta*.57);
 ALBEDO=max(luz(c,world,CAMERA_POSITION_WORLD,true),c*.27);
}
