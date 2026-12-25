shader_type spatial;
render_mode unshaded,cull_disabled,skip_vertex_transform;
// Ocho vistas de la estatua: elige la que toca según por dónde se la mira.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D vistas:source_color,filter_nearest_mipmap,repeat_disable;
varying flat float vista;
void vertex(){
 vec3 eje=MODEL_MATRIX[3].xyz;
 vec2 d=normalize(CAMERA_POSITION_WORLD.xz-eje.xz+vec2(.0001));
 vec3 derecha=vec3(d.y,0.,-d.x);
 vec3 frente=-normalize(MODEL_MATRIX[2].xyz);
 vista=mod(round(atan(dot(frente,derecha),dot(frente,vec3(d.x,0.,d.y)))/(PI*.25))+8.,8.);
 world=eje+derecha*VERTEX.x+vec3(0.,VERTEX.y,0.);
 VERTEX=(VIEW_MATRIX*vec4(world,1.)).xyz;
}
void fragment(){
 vec4 c=texture(vistas,(UV+vec2(mod(vista,4.),floor(vista/4.)))/vec2(4.,2.));
 if(c.a<.5)discard;
 ALBEDO=luz(c.rgb*vec3(1.42,1.26,1.08),world,CAMERA_POSITION_WORLD,false);
}
