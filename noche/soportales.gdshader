shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
#include "res://noche/apliques_misa.gdshaderinc"
uniform sampler2D grano:filter_nearest_mipmap,repeat_enable;
uniform sampler2D estuco : source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D caliza : source_color,filter_nearest_mipmap,repeat_enable;
uniform vec3 faroles[12];
uniform int cuantos_faroles=0;
uniform int tipo=0; // 0 estuco, 1 persiana metálica, 2 puerta de madera
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 // Proyección métrica estable en pared, pilares y techo. El techo ya no
 // estira una textura vertical; comparte la granulometría del Centro.
 vec3 horizontal=abs(n.y)>.70?vec3(1.,0.,0.):normalize(cross(vec3(0.,1.,0.),n));
 vec2 m=abs(n.y)>.70?world.xz:vec2(dot(world,horizontal),-world.y);
 m+=vec2(dot(world,n)*.13,dot(world,n)*.31);
 vec4 amplio=texture(grano,m*.19+vec2(.17,.61));
 vec4 cal=texture(grano,m*.74+vec2(.11,.23));
 vec4 poro=texture(grano,m*3.1+vec2(.57,.03));
 float textura=cal.r;
 float humedad=amplio.b;
 float base=1.-smoothstep(.0,.30,world.y);
 vec3 c=COLOR.rgb*(.82+.24*textura)*(1.-base*.23);
 if(tipo==0 || tipo==4 || tipo==5){
  // Paños con el estuco pintado de la fachada blanca; pilares, basas y zócalo con
  // la caliza de sillares, sin deformar para que las hiladas queden a nivel.
  bool piedra=tipo==4||tipo==5;
  bool techo_=abs(n.y)>.70;
  float metal=smoothstep(.15,.55,dot(COLOR.rgb,vec3(.333)));
  vec2 irregular=vec2(sin(m.y*.71+m.x*.19),sin(m.x*.52-m.y*.16))*.05;
  vec3 pigmento;
  if(piedra)pigmento=texture(caliza,m/1.36+vec2(.17,.02)).rgb;
  else pigmento=texture(estuco,m*.235+vec2(.17,.43)+irregular).rgb;
  if(techo_&&!piedra){
   // Techo: el mismo yeso, más apagado y con el humo de las velas.
   float humo=smoothstep(.42,.78,amplio.b*.7+amplio.r*.3);
   pigmento=mix(pigmento,vec3(dot(pigmento,vec3(.3,.59,.11))),.35)*mix(vec3(.90,.87,.80),vec3(.42,.38,.35),humo*.75);
  }else if(!piedra)pigmento*=vec3(1.,.955,.86);
  vec3 pintura=pigmento*mix(vec3(.83),COLOR.rgb, .20)*1.12;
  float base_humeda=(1.-smoothstep(.10,.95,world.y))*(.36+.64*amplio.b);
  float escurrido=smoothstep(.68,.87,texture(grano,m*vec2(.73,.095)+vec2(.43,.11)).a);
  pintura*=1.-base_humeda*(piedra?.34:.28)-escurrido*(techo_?0.:.13);
  // Sombra suave en la unión de techo y pared, sin simular grietas en cada cara.
  float techo=abs(n.y)>.70? .82 : 1.-.16*smoothstep(3.08,3.44,world.y)*(1.-smoothstep(3.49,3.70,world.y));
  pintura*=techo;
  c=mix(c,pintura,metal);
 }else if(tipo==1){
  float ranura=smoothstep(.04,.18,abs(fract(UV.y*26.)-.5));
  float desgaste=.83+.24*textura;
  c*=mix(.48,1.,ranura)*desgaste;
  if(UV.x<.025||UV.x>.975)c*=.65;
 }else if(tipo==3){
  vec2 red=UV*vec2(8.,13.);
  float uno=abs(fract(red.x+red.y)-.5);
  float dos=abs(fract(red.x-red.y)-.5);
  float metal=1.-smoothstep(.06,.12,min(uno,dos));
  c=mix(vec3(.026,.030,.037),c*vec3(.85,.88,.92),metal);
 }else{
  vec2 panel=fract(UV*vec2(2.,4.));
  float ranura=smoothstep(.018,.075,min(min(panel.x,1.-panel.x),min(panel.y,1.-panel.y)));
  c*=mix(.43,1.10,ranura)*(.75+.4*textura);
  if(abs(UV.x-.5)<.013)c*=.45;
  if(distance(UV,vec2(.55,.53))<.021)c=vec3(.39,.24,.065);
 }
 float orientacion=.68+.32*abs(dot(n,normalize(vec3(.43,.34,.83))));
 if(tipo==0||tipo==4||tipo==5){
  vec2 glow=texture(heat,(world.xz+vec2(60.5,256.5))/768.).rg;
  float fire=glow.x*mix(.91+.079*sin(TIME*9.+glow.y*12.),1.,smoothstep(.98,1.,glow.y))*max(.26,1.-max(0.,world.y-3.)*.103);
  float lunar=.64+.47*abs(dot(n,normalize(vec3(.54,.58,-.61))));
  float near_fill=(1.-smoothstep(.9,14.,distance(CAMERA_POSITION_WORLD,world)))*.09;
  vec3 moon=c*(vec3(.21,.255,.34)*lunar+vec3(.7,.79,.88)*near_fill);
  vec3 ember=(c*.92+vec3(.025,.016,.012))*vec3(1.,.45,.22)*fire*.90;
  ALBEDO=moon+ember+vec3(.006,.009,.018);
 }else{
  ALBEDO=luz(c,world,CAMERA_POSITION_WORLD,false)*orientacion;
 }
 float farol=0.;
 for(int i=0;i<cuantos_faroles;i++){
  vec3 v=faroles[i]-world;float q=dot(v,v);
  if(q<42.){float f=1.-q/42.;farol+=f*f/(1.+.22*q)*(.35+.65*abs(dot(n,v))/sqrt(q+.01));}
 }
 ALBEDO+=c*vec3(1.,.66,.34)*min(farol,1.1)*(.93+.07*sin(TIME*7.+world.x))*1.05;
 ALBEDO+=c*luz_apliques_misa(world,n);
}
