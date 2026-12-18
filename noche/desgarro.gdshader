shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D skin:source_color,filter_nearest,repeat_disable;
uniform vec4 crop;
uniform float cutoff;
void fragment(){
 vec4 col=texture(skin,UV);
 if(col.a<cutoff)discard;
 vec2 p=(UV-crop.xy)/crop.zw;
 vec2 edge=min(p,1.-p);
 vec2 grid=floor(UV*vec2(textureSize(skin,0))/6.);
 float f=fract(sin(dot(grid,vec2(13.762,51.477)))*1734.4);
 float d=min(edge.x,edge.y)-f*.095;
 if(d<0.)discard;
 vec3 wound=mix(vec3(.132,.003,.008),vec3(.86,.045,.02),step(.59,f));
 ALBEDO=mix(wound,col.rgb*vec3(.87,.41,.38),smoothstep(.035,.12,d));
}
