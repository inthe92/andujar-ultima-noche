shader_type spatial;
// Dos muestras de nube sólo sobre el fondo, sin copiar la profundidad,
// luces ni regenerar el cubemap del Sky estático.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
uniform sampler2D nubes : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D humo : source_color, filter_linear_mipmap, repeat_enable;
uniform float reloj = 0.;
uniform vec3 centro = vec3(0.0,0.0,0.0);
void vertex(){
 // Profundidad levemente mayor que el fondo; el mapa opaco siempre ocluye.
 // CLIP_SPACE_FAR distingue Compatibility (-1) de Forward+/Mobile (0).
 POSITION=vec4(VERTEX.xy,CLIP_SPACE_FAR+0.00001,1.0);
}
vec2 angular(vec3 d){
 return vec2(atan(d.x,-d.z)/(2.*PI)+.5,acos(clamp(d.y,-1.,1.))/PI);
}
void fragment(){
 vec2 ndc=SCREEN_UV*2.-1.;
 vec4 r=INV_PROJECTION_MATRIX*vec4(ndc,CLIP_SPACE_FAR,1.);
 vec3 d=normalize((INV_VIEW_MATRIX*vec4(normalize(r.xyz),0.)).xyz);
 // Dos distancias virtuales: el acercamiento/lateralidad altera el azimut
 // y latitud de cada capa por separado, sin mover el panorama base.
 vec3 des=CAMERA_POSITION_WORLD-centro;
 vec2 a=angular(normalize(d*460.+des));
 vec2 b=angular(normalize(d*260.+des));
 float visible_cielo=smoothstep(.04,.18,d.y);
 vec2 uv1=vec2(a.x+reloj*.0015,clamp(a.y*2.,.001,.999));
 vec2 gx1=dFdx(uv1);vec2 gy1=dFdy(uv1);gx1.x-=round(gx1.x);gy1.x-=round(gy1.x);
 vec4 primera=textureGrad(nubes,uv1,gx1,gy1);
 float banda=smoothstep(.10,.18,b.y)*(1.-smoothstep(.42,.49,b.y));
 vec2 uv2=vec2(b.x*3.-reloj*.0032,clamp((b.y-.10)/.39,.001,.999));
 vec2 gx2=dFdx(uv2);vec2 gy2=dFdy(uv2);gx2.x-=round(gx2.x);gy2.x-=round(gy2.x);
 vec4 segunda=textureGrad(humo,uv2,gx2,gy2);
 float alpha_a=primera.a*.60*visible_cielo;
 float alpha_b=segunda.a*.20*banda*visible_cielo;
 float alpha=alpha_a+alpha_b*(1.-alpha_a);
 if(alpha<.012){discard;}
 // Mezcla de dos capas transparentes. Mantener el tono infernal oscuro.
 vec3 color=(primera.rgb*alpha_a+segunda.rgb*alpha_b*(1.-alpha_a))/max(alpha,.001);
 ALBEDO=color*.91;
 ALPHA=alpha;
}
