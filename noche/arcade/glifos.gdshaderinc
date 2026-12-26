// Versos en paleohebreo: ver tools/importar_escritura.py. 32 signos por 8 renglones.
uniform sampler2D escritura:filter_nearest_mipmap,repeat_enable;
float azarg(vec2 p){return fract(sin(dot(p,vec2(41.31,289.17)))*24634.6345);}
float nubeg(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azarg(k),azarg(k+vec2(1,0)),w.x),mix(azarg(k+vec2(0,1)),azarg(k+vec2(1,1)),w.x),w.y);}
float trazo(vec2 p,vec2 a,vec2 b){vec2 u=b-a;return length(p-a-u*clamp(dot(p-a,u)/max(dot(u,u),1e-4),0.,1.));}
// p en signos y renglones, creciendo a la derecha y hacia abajo.
float glifo(vec2 p){return step(.5,texture(escritura,p/vec2(32.,8.)).r);}
