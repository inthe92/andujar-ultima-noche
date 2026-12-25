shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_opaque;
// Recibe la misma luz que la fachada y el suelo que mancha.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D atlas:source_color,filter_nearest,repeat_disable;
varying flat vec2 celda;
void vertex(){
 float n=floor(INSTANCE_CUSTOM.r*255.+.5);
 celda=vec2(mod(n,4.),floor(n/4.));
 float crece=INSTANCE_CUSTOM.g;
 if(INSTANCE_CUSTOM.a>.5){
  // Mitad de arriba, la mancha; la de abajo es el chorreón y se alarga.
  if(VERTEX.y<-.01)VERTEX.y=-(.5+INSTANCE_CUSTOM.b*4.)*crece;
 }else VERTEX.xy*=crece;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec4 c=texture(atlas,(celda+clamp(UV,.004,.996))*.25);
 if(c.a<.5)discard;
 ALBEDO=luz(c.rgb*vec3(1.75,1.,.8),world,CAMERA_POSITION_WORLD,false);
}
