shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D grit : filter_nearest_mipmap,repeat_enable;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=floor(UV*88.)/88.;
 float grain=texture(grit,uv*.63).r;
 float damp=texture(grit,uv*.19).g;
 vec2 bricks=uv*vec2(2.6,6.);
 bricks.x+=.5*mod(floor(bricks.y),2.);
 vec2 edge=min(fract(bricks),1.-fract(bricks));
 float chip=fract(sin(dot(floor(bricks),vec2(7.85,13.43)))*1638.);
 float joint=smoothstep(.02,.11,min(edge.x*2.,edge.y)+grain*.045);
 vec3 stone=COLOR.rgb*(.43+.64*grain+.36*damp);
 if(COLOR.a<.45)stone*=mix(vec3(.39,.48,.54),vec3(.72+chip*.41),joint);
 vec3 p=world-vec3(-36.,-3.6,108.);
 float depth=smoothstep(0.,3.2,-world.y);
 float fire=1.+.046*sin(TIME*9.)+.062*sin(TIME*17.3)+.025*cos(TIME*28.);
 vec3 flame=CAMERA_POSITION_WORLD+mat3(INV_VIEW_MATRIX)*vec3(.26,-.27,-.55);
 float reach=distance(flame,world);
 float zippo=fire*max(0.,1.-smoothstep(.15,4.7,reach))/(1.+reach*reach*.33);
 vec3 ambient=vec3(.023,.031,.062)+vec3(.27,.29,.34)*(1.-smoothstep(-2.,3.6,p.z));
 float mold=smoothstep(.35,.68,texture(grit,world.zy*vec2(.31,.09)+world.x*.26).r*.52+damp*.48);
 stone*=mix(vec3(1.),vec3(.31,.40,.28),mold);
 vec3 lit=stone*(ambient+zippo*vec3(1.48,.65,.225));
 if(COLOR.a<.1)lit=vec3(.21,.195,.16)*(.31+zippo*3.);
 if(COLOR.a>.95)lit=p.z>17.?vec3(.52,.14,.026):vec3(.044,.045,.058);
 ALBEDO=lit*(1.-.19*depth)+vec3(.004,.006,.013);
}
