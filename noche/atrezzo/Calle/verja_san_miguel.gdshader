shader_type spatial;
render_mode unshaded,cull_disabled;
// Murete de ladrillo viejo con zócalo, albardilla y pilares de arenisca roja, y barandilla
// gris. COLOR.a elige la pieza.
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform sampler2D ladrillo:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D caliza:source_color,filter_nearest_mipmap,repeat_enable;
varying vec3 local;
varying flat vec3 cara;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;local=VERTEX;cara=abs(NORMAL);}
// Un sillar entero de la lámina de caliza (2 columnas, 4 hiladas), teñido de arenisca.
vec3 arenisca(vec2 q,float pieza){
 vec2 celda=vec2(mod(pieza,2.),mod(pieza*2.,4.));
 vec3 c=texture(caliza,(celda+clamp(q,.015,.985))*vec2(.5,.25)).rgb;
 return c*vec3(.98,.66,.55);
}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 float hierro=step(.55,COLOR.a);
 vec2 p=vec2(world.x+world.z*.8,world.y);
 vec3 g=texture(grano,p*3.2).rgb;
 float mancha=texture(grano,p*.31).b;
 bool canto=cara.x>cara.z;
 bool encima=cara.y>.8;
 float largo=canto?local.z:local.x;
 vec3 c;
 if(hierro>.5){
  c=COLOR.rgb*(.78+.38*g.r+.18*texture(grano,p*18.).g);
  c=mix(c,c*vec3(.68,.53,.39),smoothstep(.62,.85,g.g)*.55);
 }else{
  // 1,98 m por módulo: dos repeticiones exactas, así el dibujo continúa entre tramos.
  if(COLOR.a<.12)c=texture(ladrillo,vec2(largo/.99,-local.y/.99)).rgb;
  else if(COLOR.a<.39){
   bool alb=COLOR.a>.27;
   float u=largo/.99+(alb?.5:0.);
   c=arenisca(vec2(fract(u),encima?local.z/.37+.5:(alb?(.656-local.y)/.096:(.17-local.y)/.17)),floor(u)+7.)*(alb?.86:.94);
  }else{
   float y=local.y;
   vec2 t=y<.17?vec2(0.,.17):y<.52?vec2(.17,.52):y<1.03?vec2(.52,1.03):vec2(1.03,1.16);
   float x=canto?local.z:local.x-sign(local.x)*.98;
   c=arenisca(vec2(x/.46+.5,encima?local.z/.46+.5:(t.y-y)/(t.y-t.x)),t.x*7.);
  }
  c*=vec3(1.36,1.19,1.);
  c*=.80+.40*texture(grano,p*.17).r;
  // El verdín sube del suelo y se queda en los rincones húmedos.
  float verdin=smoothstep(.38,.66,mancha)*(1.-smoothstep(.10,.62,local.y));
  c=mix(c,c*vec3(.50,.64,.36),verdin*.75);
 }
 float relieve=.76+.24*abs(dot(n,normalize(vec3(.44,.57,-.68))));
 ALBEDO=max(luz(c,world,CAMERA_POSITION_WORLD,false),c*vec3(.29,.24,.19))*relieve;
}
