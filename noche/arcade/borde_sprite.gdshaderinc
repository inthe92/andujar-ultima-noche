// Elimina el mate claro de un recorte, sin filtrar las texturas interiores.
// Nearest conserva el pixel art. Sólo un píxel claro poco saturado junto
// a transparencia consulta cuatro vecinos; el color procede del interior.
float borde_blanco(vec4 c){
 float menor=min(c.r,min(c.g,c.b));
 float mayor=max(c.r,max(c.g,c.b));
 float blanco=smoothstep(.24,.62,menor)*(1.-smoothstep(.12,.34,mayor-menor));
 return blanco;
}
vec4 borde_mezcla(vec4 c,vec4 a,vec4 b,vec4 d,vec4 e,float blanco,float intensidad){
 float hueco=1.-min(min(a.a,b.a),min(d.a,e.a));
 float borde=smoothstep(.15,.80,hueco);
 if(borde<=.001)return c;
 vec3 color=vec3(0.); float peso=0.;
 float wa=a.a*(1.-smoothstep(.22,.62,min(a.r,min(a.g,a.b))));
 float wb=b.a*(1.-smoothstep(.22,.62,min(b.r,min(b.g,b.b))));
 float wd=d.a*(1.-smoothstep(.22,.62,min(d.r,min(d.g,d.b))));
 float we=e.a*(1.-smoothstep(.22,.62,min(e.r,min(e.g,e.b))));
 color=a.rgb*wa+b.rgb*wb+d.rgb*wd+e.rgb*we; peso=wa+wb+wd+we;
 // Blanco legítimo (sólo vecinos claros) no se desatura ni se oscurece.
 if(peso<.12)return c;
 float fuerza=blanco*borde*intensidad;
 c.rgb=mix(c.rgb,color/peso,.93*fuerza);
 c.a*=1.-.62*fuerza;
 return c;
}
vec4 borde_sprite(sampler2D tex,vec2 uv,vec4 c,vec2 lo,vec2 hi,float intensidad){
 if(intensidad<=0. || c.a<=.01) return c;
 float blanco=borde_blanco(c);
 if(blanco<.025)return c;
 vec2 px=1./vec2(textureSize(tex,0));
 vec4 a=texture(tex,clamp(uv+vec2(px.x,0.),lo,hi));
 vec4 b=texture(tex,clamp(uv-vec2(px.x,0.),lo,hi));
 vec4 d=texture(tex,clamp(uv+vec2(0.,px.y),lo,hi));
 vec4 e=texture(tex,clamp(uv-vec2(0.,px.y),lo,hi));
 return borde_mezcla(c,a,b,d,e,blanco,intensidad);
}
