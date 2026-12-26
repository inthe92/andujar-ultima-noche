shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
// Obra del Santuario en una sola malla. La capa viene en COLOR.a (en dieciseisavos):
// 0 teja roja, 1 teja vieja, 2 rasilla, 3 cal, 4 madera, 5 liso, 6 sillar, 7 granito, 8 brasa, 9 zócalo de río.
uniform sampler2DArray lamina:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D tablones:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D sillares:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D granito:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D zocalo:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform float lava=-99.; // cota del río de lava, si lo hay
uniform vec4 cauce=vec4(0.); // sus dos brazos: centro y medio ancho
uniform float flota=0.; // cuánto cabecea lo que levita; la fase va en UV2.x
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){VERTEX.y+=flota*sin(TIME*.9+UV2.x*6.283);world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 n=dot(n,CAMERA_POSITION_WORLD-world)<0.?-n:n;
 int capa=int(COLOR.a*16.+.5);
 vec3 c=COLOR.rgb;float brasa=0.;
 float mancha=nube(world.xz*.16+world.y*.11);
 if(capa==6)c*=texture(sillares,UV/4.6).rgb*vec3(1.16,1.02,.86)*(.80+.36*mancha);
 else if(capa==9){
  c*=texture(zocalo,UV/4.2).rgb*1.25;brasa=smoothstep(.34,.62,c.r-c.g*1.2);
 }
 else if(capa==7){
  vec3 lado=abs(n);
  c*=(texture(granito,world.zy/3.4).rgb*lado.x+texture(granito,world.xy/3.4).rgb*lado.z+texture(granito,world.xz/3.4).rgb*lado.y)/(lado.x+lado.y+lado.z)*(.86+.34*mancha);
 }
 else if(capa==4)c*=texture(tablones,vec2(UV.x/4.9,UV.y/2.6)).rgb*vec3(1.42,1.30,1.14);
 else if(capa<4){
  vec3 obra=texture(lamina,vec3(UV,float(capa))).rgb;
  if(capa==3){
   float roto=nube(UV*vec2(.55,.8)*3.2);
   vec3 lisa=vec3(.70,.66,.60)*(.90+.14*azar(floor(UV*80.)))*(.86+.2*azar(floor(UV*vec2(26.,3.))));
   obra=mix(lisa,obra,step(.60,roto+.10*azar(floor(UV*40.))));
  }
  c*=obra*(.80+.34*mancha);
 }
 if(capa==8)ALBEDO=c*(.88+.12*sin(TIME*7.+world.x*2.+world.z*3.));
 else{
  float luna=.70+.66*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
  vec3 l=luz(c,world,CAMERA_POSITION_WORLD,false)*luna;
  l+=c*vec3(.44,.22,.14)*(.50+.50*max(n.y,0.));
  if(lava>-50.){
   // La lava alumbra desde abajo: bóvedas, pilas y todo lo que mire al río.
   float cerca=min(abs(world.x-cauce.x)-cauce.y,abs(world.x-cauce.z)-cauce.w);
   float sube=exp(-max(0.,world.y-lava)*.30)*(1.-smoothstep(0.,9.,cerca))*(.42+.58*max(-n.y,0.));
   l+=(c*1.5+.05)*vec3(1.,.36,.08)*sube*(.90+.10*sin(TIME*2.3+world.x*.6+world.z*.4));
   l+=c*vec3(1.6,.9,.5)*brasa*(.75+.25*sin(TIME*3.+world.x*2.));
  }
  ALBEDO=l;
 }
}
