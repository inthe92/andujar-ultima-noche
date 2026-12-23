// Luz ambiental y rebote de las luminarias/hogueras ya presentes en el Centro.
// Conserva luz directa y sombras de Godot. No crea una luz por árbol.
#include "res://noche/ambiente/brisa_urbana.gdshaderinc"
uniform sampler2D atlas : source_color, filter_nearest_mipmap, repeat_disable;
uniform sampler2D heat : filter_linear, repeat_disable;
uniform vec4 tinta : source_color = vec4(1.);
uniform float rugosidad=.92;
uniform float metal=0.;
uniform float recorte=.4;
uniform float follaje=0.;
uniform float viento : hint_range(0.,1.)=1.;
uniform float tipo_contenedor=0.;
uniform float intensidad_modelo : hint_range(0.,1.)=1.;
varying vec3 world;
varying vec3 normal_world;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 // Solo las tarjetas de hojas; troncos, ramas y contenedores permanecen fijos.
 if(follaje>.5){
  float cerca=1.-smoothstep(22.,44.,distance(CAMERA_POSITION_WORLD,p));
  VERTEX+=transpose(MODEL_NORMAL_MATRIX)*brisa_urbana(p,TIME)*(.065*viento*cerca);
 }
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal_world=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
vec3 rebote_atrezzo(vec3 ink,vec3 ojo){
 vec2 huv=(world.xz+vec2(60.5,256.5))/768.;
 vec2 em=texture(heat,huv).rg;
 // Rebote de color a través del pequeño entorno del objeto: se prolonga
 // con suavidad el calor de una hoguera cercana sin añadir emisores.
 float alrededor=max(max(texture(heat,huv+vec2(2.,0.)/768.).r,texture(heat,huv-vec2(2.,0.)/768.).r),
                    max(texture(heat,huv+vec2(0.,2.)/768.).r,texture(heat,huv-vec2(0.,2.)/768.).r));
 float v=.9+.094*sin(TIME*9.+em.y*12.)+.045*cos(21.*TIME+world.x*.72);
 v=mix(v,1.,smoothstep(.98,1.,em.y));
 float warm=max(em.x,alrededor*.48)*v*max(.30,1.-max(0.,world.y-2.8)*.10);
 vec3 n=normalize(normal_world);
 float lunar=mix(max(0.,dot(n,normalize(vec3(.47,.67,-.57)))),abs(dot(n,normalize(vec3(.47,.67,-.57)))),follaje);
 float forma=.62+.38*lunar;
 float cercania=1.-smoothstep(2.,16.,distance(ojo,world));
 // Realce moderado de tonos medios: incluso las hojas oscuras mantienen
 // su color verde y silueta, sin llevar el pavimento o fachadas a claridad diurna.
 vec3 alzados=mix(ink,pow(max(ink,vec3(0.)),vec3(.69)),.48);
 vec3 frio=vec3(.23,.30,.42)*forma+vec3(.055,.066,.080)*cercania+vec3(.042,.047,.058)*tipo_contenedor;
 vec3 caliente=vec3(.79,.43,.20)*warm*(.62+.38*max(.0,dot(n,normalize(vec3(.34,-.88,.18)))));
 vec3 reflejo=tipo_contenedor*vec3(.018,.021,.027)*(.20+.80*lunar)*sqrt(max(ink,vec3(0.)));
 return (alzados*(frio+caliente)+reflejo)*intensidad_modelo;
}
