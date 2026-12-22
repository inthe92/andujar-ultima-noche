shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D grano:filter_linear_mipmap,repeat_enable;
uniform float envejecimiento : hint_range(0.,1.)=.85;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 v=normalize(CAMERA_POSITION_WORLD-world);
 vec3 facing=dot(n,v)<0.?-n:n;
 // Proyección métrica estable, con costras irregulares y restos de pintura.
 vec2 p=vec2(world.x+world.z,world.y);
 vec2 p2=vec2(world.x-world.z,world.y);
 vec4 macro=texture(grano,p*vec2(1.21,.38)+vec2(.17,.53));
 vec4 mottle=texture(grano,p2*vec2(3.30,1.22)+vec2(.43,.19));
 vec4 pit=texture(grano,p*vec2(13.0,12.0)+vec2(.02,.77));
 float run=texture(grano,p2*vec2(6.6,.24)+vec2(.15,.83)).b;
 float damp=1.-smoothstep(.20,1.65,world.y);
 float joint=1.-COLOR.a;
 float field=.44*macro.b+.28*mottle.r+.18*mottle.g+.10*pit.r;
 field+=.14*damp+.18*joint+.10*smoothstep(.53,.72,run);
 float threshold=mix(.78,.46,envejecimiento);
 float rust=smoothstep(threshold-.045,threshold+.045,field);
 // Pequeñas islas descascarilladas, bordes muy finos de hierro desnudo.
 float edge=smoothstep(threshold-.065,threshold-.035,field)*(1.-smoothstep(threshold-.025,threshold+.035,field));
 float scale=clamp(.24+.44*mottle.r+.32*pit.g,0.,1.);
 vec3 metal=COLOR.rgb*(.82+.23*pit.r+.12*macro.r);
 vec3 dark=vec3(.18,.047,.018);
 vec3 orange=vec3(.58,.235,.072);
 vec3 oxide=mix(dark,orange,scale)*(.78+.36*macro.r);
 float pitting=smoothstep(.68,.87,pit.b)*.22;
 oxide*=1.-pitting;
 vec3 c=mix(metal,oxide,rust);
 c*=1.-edge*.23;
 c+=vec3(.085,.041,.018)*edge;
 float profile=.62+.38*abs(dot(n,normalize(vec3(.48,.38,.76))));
 vec2 hot=texture(heat,(world.xz+vec2(60.5,256.5))/768.).rg;
 float shine=pow(max(0.,dot(reflect(-normalize(vec3(.4,.65,-.42)),facing),v)),14.);
 float rim=pow(1.-abs(dot(n,v)),2.8);
 // Patina cálida reconocible incluso bajo la iluminación azul nocturna;
 // el metal sano conserva el brillo, el óxido es mate y más oscuro.
 vec3 tint=max(luz(c,world,CAMERA_POSITION_WORLD,false),c*vec3(.14,.16,.19))*profile;
 tint+=oxide*rust*vec3(.075,.035,.012);
 ALBEDO=tint+vec3(.25,.33,.46)*(shine*.060+rim*.021)*(1.-rust*.82)
      +vec3(1.,.51,.19)*hot.x*rim*.045*(1.-rust*.55);
}
