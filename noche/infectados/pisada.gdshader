shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

instance uniform vec4 pies;
instance uniform vec4 rodillas;
instance uniform vec4 tronco;
instance uniform vec4 hombros;
instance uniform vec4 codos;
instance uniform vec4 manos;
instance uniform vec4 apoyo;
varying vec2 plano;

void vertex(){
 plano=VERTEX.xz;
}

float tramo(vec2 p,vec2 a,vec2 b,float radio,float penumbra){
 vec2 v=b-a;
 float t=clamp(dot(p-a,v)/max(dot(v,v),.00001),0.,1.);
 return 1.-smoothstep(radio*.42,radio+penumbra,length(p-a-t*v));
}

void fragment(){
 vec2 p=plano;
 float sombra=tramo(p,tronco.xy,tronco.zw,.205,.17);
 sombra=max(sombra,tramo(p,hombros.xy,hombros.zw,.14,.12));
 sombra=max(sombra,tramo(p,hombros.xy,codos.xy,.085,.12));
 sombra=max(sombra,tramo(p,hombros.zw,codos.zw,.085,.12));
 sombra=max(sombra,tramo(p,codos.xy,manos.xy,.075,.12));
 sombra=max(sombra,tramo(p,codos.zw,manos.zw,.075,.12));
 sombra=max(sombra,tramo(p,tronco.xy,rodillas.xy,.11,.08));
 sombra=max(sombra,tramo(p,tronco.xy,rodillas.zw,.11,.08));
 sombra=max(sombra,tramo(p,rodillas.xy,pies.xy,.09,.055));
 sombra=max(sombra,tramo(p,rodillas.zw,pies.zw,.09,.055));
 vec2 punta=vec2(0.,.115);
 float contacto=max(apoyo.x*tramo(p,pies.xy,pies.xy+punta,.12,.08),
                    apoyo.y*tramo(p,pies.zw,pies.zw+punta,.12,.08));
 ALBEDO=vec3(.003,.004,.008);
 ALPHA=(1.-(1.-.72*contacto)*(1.-sombra*apoyo.z))*apoyo.w;
}
