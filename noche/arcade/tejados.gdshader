shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// Cubiertas del Arcade. La capa viene en COLOR.a (en octavos): teja roja, teja vieja,
// rasilla, cal con ladrillo, madera y color liso.
uniform sampler2DArray lamina:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
// Doce hiladas de tablones: cada tabla de las pasarelas usa una entera.
uniform sampler2D tablones:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 n=dot(n,CAMERA_POSITION_WORLD-world)<0.?-n:n;
 int capa=int(COLOR.a*8.+.5);
 vec3 c=COLOR.rgb;
 if(capa==4){
  // UV.x va en metros a lo largo; la parte entera de UV.y dice qué tabla es.
  float serie=floor(UV.y+.001);
  float corte=azar(vec2(serie,3.7));
  vec2 m=vec2(UV.x/4.9+corte,(mod(serie*5.,12.)+clamp((UV.y-serie)/.9,.03,.97))/12.);
  c=textureGrad(tablones,m,vec2(dFdx(UV.x)/4.9,dFdx(UV.y)/10.8),vec2(dFdy(UV.x)/4.9,dFdy(UV.y)/10.8)).rgb;
  c*=vec3(1.42,1.30,1.14)*(.84+.30*corte);
 }else if(capa<4){
  vec3 obra=texture(lamina,vec3(UV,float(capa))).rgb;
  // Manchas grandes de humedad y solera, para que la lámina no se repita a la vista.
  vec2 g=world.xz*.13+world.y*.07;vec2 k=floor(g);vec2 w=fract(g);w=w*w*(3.-2.*w);
  float mancha=mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);
  if(capa==3){
   // Los paños grandes son cal; el ladrillo asoma sólo donde se ha caído.
   vec2 g2=vec2(UV.x*.55,UV.y*.8);vec2 k2=floor(g2);vec2 w2=fract(g2);w2=w2*w2*(3.-2.*w2);
   float roto=mix(mix(azar(k2),azar(k2+vec2(1,0)),w2.x),mix(azar(k2+vec2(0,1)),azar(k2+vec2(1,1)),w2.x),w2.y);
   vec3 lisa=vec3(.70,.66,.60)*(.90+.14*azar(floor(UV*vec2(80.,80.))))*(.86+.2*azar(floor(UV*vec2(26.,3.))));
   obra=mix(lisa,obra,step(.56,roto+.10*azar(floor(UV*40.))));
  }
  c*=obra*(.80+.34*mancha);
 }
 // Cada faldón recibe la luna según a dónde mira: así se lee la forma desde lejos.
 float luna=.78+.62*max(0.,dot(n,normalize(vec3(.54,.62,-.57))));
 vec3 l=luz(c,world,CAMERA_POSITION_WORLD,false)*luna;
 // El cielo en llamas tiñe lo que mira hacia arriba.
 l+=c*vec3(.40,.20,.14)*(.35+.65*max(n.y,0.));
 ALBEDO=l;
}
