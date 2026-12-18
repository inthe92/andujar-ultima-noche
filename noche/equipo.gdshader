shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec3 shirt : source_color;
uniform vec2 cell;
uniform bool mirrored;
uniform bool tool;
uniform bool firing;

void fragment(){
 vec2 uv=UV;
 if(mirrored) uv.x=1.0-uv.x;
 vec4 ink=texture(atlas,(uv+cell)/3.0);
 if(ink.a<0.56) discard;
 if(tool && cell.y==1.0 && uv.x>0.70 && uv.y<0.44) discard;
 float cyan=min(ink.g,ink.b)-ink.r;
 vec3 cloth=shirt*max(ink.g,ink.b)*1.3;
 ALBEDO=mix(ink.rgb,cloth,smoothstep(0.025,0.12,cyan));
 if(firing && cell.y<2.0) ALBEDO+=vec3(.62,.27,.055)*max(0.,1.-length(uv-vec2(.55,.36))*3.4);
}
