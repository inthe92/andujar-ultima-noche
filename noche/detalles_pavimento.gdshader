shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform int tipo=0; // 0 tapa de fundición, 1 sumidero, 2 pintura, 3 piedra rota.
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float anillo(float r,float at,float ancho){return 1.-smoothstep(ancho*.6,ancho,abs(r-at));}
void fragment(){
 vec2 uv=UV;
 vec2 p=world.xz;
 vec4 viejo=texture(grano,p*1.72+vec2(.34,.7));
 vec4 fino=texture(grano,p*12.3+vec2(.5,.2));
 vec3 base=COLOR.rgb;
 float relieve=0.;
 if(tipo==0){
  vec2 q=uv*2.-1.;
  float r=length(q);
  if(r>1.) discard;
  float edge=anillo(r,.965,.035);
  float junta=anillo(r,.88,.025);
  float aro=anillo(r,.80,.018);
  vec2 d=vec2(q.x+q.y,q.y-q.x)*6.8;
  float metal=(step(abs(fract(d.x)-.5),.09)+step(abs(fract(d.y)-.5),.09))*.5;
  float trama=metal*step(r,.77)*step(.15,r);
  float perno=0.;
  float theta=atan(q.y,q.x);
  float sector=cos(theta*8.);
  perno=anillo(r,.926,.028)*smoothstep(.88,.97,sector);
  float logo=anillo(r,.17,.025)+step(abs(q.x),.035)*step(abs(q.y),.10);
  base*=.62+.20*viejo.r+.10*fino.g+trama*.35+aro*.24+edge*.29+perno*.38+logo*.18;
  base*=1.-junta*.42;
  relieve=edge*.48+trama*.32+aro*.24+perno*.34;
 }else if(tipo==1){
  float frame=step(abs(uv.x-.5),.44)*step(abs(uv.y-.5),.43);
  float metal=step(.51,fract(uv.x*10.))+step(abs(uv.y-.5),.035)*.72;
  float bar=clamp(metal,0.,1.);
  base=mix(base*vec3(.11,.12,.17),base*(.72+.35*fino.r),bar*frame+(1.-frame));
  relieve=bar*frame*.34+(1.-frame)*.27;
 }else if(tipo==2){
  // Parches irregulares recortados: el asfalto reaparece en la señal gastada.
  float filo=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
  float rotura=.46*viejo.r+.28*viejo.g+.26*fino.r;
  if(filo<.035+.055*viejo.b || rotura<.285) discard;
  base*=.50+.33*viejo.r+.16*fino.r;
  base=mix(base,base*.57,smoothstep(.35,.52,viejo.b)*.32);
 }else{
  float manchas=.67+.29*viejo.r+.09*fino.g;
  base*=manchas;
  // Mancha recortada con borde irregular en el canto desgastado.
  float frac_x=abs(uv.x-.5);
  float frac_y=abs(uv.y-.5);
  if(frac_x+frac_y*.33>.57+.095*fino.g) discard;
  float grieta=abs(uv.x-.40-.16*uv.y-.12*(viejo.g-.5));
  base*=mix(.53,1.,smoothstep(.018,.064,grieta));
 }
 if(tipo<=1){
  float oxido=smoothstep(.55,.78,viejo.b*.70+fino.r*.30);
  base=mix(base,vec3(.29,.103,.036)*(.74+.32*fino.r),oxido*.64);
  relieve*=1.-oxido*.66;
 }
 vec3 noct=luz(base,world,CAMERA_POSITION_WORLD,true);
 vec3 reflejo=vec3(.075,.095,.135)*relieve*.14;
 ALBEDO=noct*(.91+.12*viejo.g)+reflejo;
}
