shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
 float bulb=smoothstep(.43,.88,COLOR.r);
 ALBEDO=COLOR.rgb*(.28+1.6*bulb);
}
