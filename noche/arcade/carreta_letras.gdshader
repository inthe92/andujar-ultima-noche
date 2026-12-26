shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// Aro de escritura en el aire: se lee por las dos caras.
uniform sampler2D escritura:filter_nearest_mipmap,repeat_enable;
uniform vec3 frio:source_color=vec3(.56,1.,.90);
uniform float fuerza=1.;
void fragment(){
 float u=(FRONT_FACING?UV.x:1.-UV.x)+TIME*.012*(FRONT_FACING?1.:-1.);
 float g=step(.5,texture(escritura,vec2(u,UV.y/8.)).r);
 float raya=step(.955,abs(UV.y*2.-1.));
 ALBEDO=frio*(g*(.55+.35*sin(TIME*1.3+u*18.))+raya*.35)*fuerza;
}
