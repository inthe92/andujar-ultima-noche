shader_type sky;
uniform vec3 horizonte : source_color = vec3(.52,.105,.065);
uniform vec3 cenit : source_color = vec3(.038,.05,.134);
uniform vec3 bruma_baja : source_color = vec3(.42,.115,.109);
uniform vec3 bruma_alta : source_color = vec3(.083,.064,.13);
uniform vec3 luna : source_color = vec3(.97,.83,.62);
uniform vec3 halo_lunar : source_color = vec3(.245,.39,.61);
uniform float estrellas : hint_range(0.,1.) = .55;
uniform float cobertura : hint_range(0.,1.) = .89;
float h(vec2 p){return fract(sin(dot(p,vec2(117.31,73.64)))*19237.274);}
float noise2(vec2 uv){
 vec2 q=floor(uv),v=smoothstep(vec2(0.),vec2(1.),fract(uv));
 return mix(mix(h(q),h(q+vec2(1,0)),v.x),mix(h(q+vec2(0,1)),h(q+vec2(1,1)),v.x),v.y);
}
void sky(){
 vec3 d=floor(EYEDIR*440.)/440.;
 vec2 p=vec2(atan(d.x,-d.z),d.y);
 float m=length(d-normalize(vec3(.18,.31,-1.)));
 vec2 q=p*vec2(3.2,9.)+vec2(TIME*.027,0.);
 float cloud=noise2(q)*.59+noise2(q*2.37)*.24+noise2(q*5.31)*.13+noise2(q*13.)*.04;
 vec3 base=mix(horizonte,cenit,smoothstep(-.075,.22,d.y));
 base+=halo_lunar*exp(-9.*m);
 base+=vec3(estrellas)*step(.997,h(floor(p*204.)))*smoothstep(.06,.22,d.y);
 if(m<.063)base=luna*(.71+.36*noise2(p*75.));
 vec3 smoke=mix(bruma_baja,bruma_alta,smoothstep(.0,.32,d.y));
 COLOR=mix(base,smoke,smoothstep(.35,.76,cloud)*cobertura);
}
