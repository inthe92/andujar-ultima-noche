shader_type spatial;
render_mode unshaded;
#include "res://noche/luz.gdshaderinc"
// Relieve del cerro. COLOR: r losa, g tierra, b asfalto; lo que falta es hierba.
// Lo empinado es granito vivo y, hacia abajo, lo enciende la lava.
uniform sampler2D losas:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D hierba:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D tierra:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform sampler2D granito:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform float lava=-8.5; // cota del río o del mar que lo enciende
uniform vec3 tinte=vec3(1.); // color de la tierra y la roca del sitio
uniform sampler2D calzada:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform float carril=0.; // ancho en metros de cada carril; 0, empedrado menudo
uniform float grano_tierra=4.2;
uniform sampler2D orilla:source_color,filter_nearest_mipmap_anisotropic,repeat_enable;
uniform float flota=0.; // cuánto cabecea lo que levita; la fase va en UV2.x
varying vec3 cara;
float azar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float nube(vec2 p){vec2 k=floor(p);vec2 w=fract(p);w=w*w*(3.-2.*w);return mix(mix(azar(k),azar(k+vec2(1,0)),w.x),mix(azar(k+vec2(0,1)),azar(k+vec2(1,1)),w.x),w.y);}
void vertex(){VERTEX.y+=flota*sin(TIME*.9+UV2.x*6.283);world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;cara=NORMAL;}
void fragment(){
 vec3 n=normalize(cara);
 vec2 p=world.xz;
 // Las lindes entre suelos se rompen en píxeles, no en un degradado.
 float mota=(nube(floor(p*9.)*.21)-.5)*.62+(azar(floor(p*9.))-.5)*.22;
 vec4 q=vec4(COLOR.rgb,1.-COLOR.r-COLOR.g-COLOR.b)+vec4(mota,-mota*.6,mota*.4,-mota);
 float gran=nube(p*.11);
 vec3 c;
 if(q.r>q.g&&q.r>q.b&&q.r>q.a)c=texture(losas,p/3.8).rgb*1.12;
 else if(carril>0.)c=texture(calzada,vec2(p.y,p.x)/carril).rgb*1.05;
 else if(q.b>q.g&&q.b>q.a){
  // Empedrado menudo y gastado; en los baches asoma la tierra.
  vec3 canto=texture(losas,p/2.1).rgb;float gris=dot(canto,vec3(.3,.5,.2));
  c=mix(canto,vec3(gris)*vec3(1.,.95,.90),.62)*.80;
  c=mix(c,texture(tierra,p/3.1).rgb*.80,smoothstep(.56,.70,nube(p*.23+5.)+mota*.35));
 }
 else if(q.g>q.a)c=texture(tierra,p/grano_tierra).rgb*1.02*tinte;
 else c=texture(hierba,p/5.2).rgb*vec3(1.22,1.24,1.1);
 c*=.74+.46*gran;
 float roca=smoothstep(.80,.70,n.y+mota*.10);
 vec3 lado=abs(n);
 vec3 r=(texture(granito,world.zy/5.).rgb*lado.x+texture(granito,world.xy/5.).rgb*lado.z+texture(granito,p/5.).rgb*lado.y)/(lado.x+lado.y+lado.z);
 c=mix(c,r*tinte*(.85+.25*gran),roca);
 // Junto a la lava, la tierra está quemada y se le abren las grietas.
 float hondo=lava<0.?5.5:.95;
 float quema=step(world.y+mota*(lava<0.?3.4:1.1),lava+hondo)*step(COLOR.r,.5);
 vec3 ne=(texture(orilla,world.zy/4.6).rgb*lado.x+texture(orilla,world.xy/4.6).rgb*lado.z+texture(orilla,p/4.6).rgb*lado.y)/(lado.x+lado.y+lado.z);
 c=mix(c,ne*1.25,quema);float brasa=quema*smoothstep(.20,.46,ne.r-ne.g*1.2);
 float luna=.66+.72*max(0.,dot(n,normalize(vec3(-.52,.62,-.58))));
 vec3 l=luz(c,world,CAMERA_POSITION_WORLD,n.y>.8)*luna;
 l+=c*vec3(.40,.20,.14)*(.35+.65*max(n.y,0.));
 float pie=smoothstep(lava+mix(10.,1.45,step(0.,lava)),lava,world.y);
 l+=vec3(1.,.26,.04)*pie*(.10+c.r*.9);
 l+=c*vec3(1.7,.9,.5)*brasa*(.8+.2*sin(TIME*1.9+p.x*.7+p.y*.5));
 ALBEDO=l;
}
