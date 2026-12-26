shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,skip_vertex_transform;
// Burbujas, chorros, llamas y placas de la lava, todo en un lote y sin guion: cada
// pieza sabe su hora. INSTANCE_CUSTOM: clase (0 burbuja, 1 chorro, 2 llamas,
// 3 placa a la deriva), fase, periodo y recorrido de la placa.
uniform sampler2D hoja:source_color,filter_nearest_mipmap,repeat_disable;
uniform float alcance=156.;
uniform vec3 horizonte:source_color=vec3(.40,.095,.040);
varying flat float celda;
varying flat float espejo;
varying vec3 mundo;
void vertex(){
 vec4 d=INSTANCE_CUSTOM;vec3 eje=MODEL_MATRIX[3].xyz;float lado=length(MODEL_MATRIX[1].xyz);
 float t=fract(TIME/d.z+d.y);float vuelta=floor(TIME/d.z+d.y);float talla=1.;
 espejo=mod(vuelta,2.);celda=0.;
 if(d.x<.5){
  // Se hincha despacio, revienta deprisa y el resto del tiempo no está.
  float k=t*d.z;
  celda=k<.55?0.:k<1.25?1.:k<1.50?2.:3.;
  talla=k<.55?.35+k*1.18:k<1.25?.80+.20*sin((k-.55)*7.):1.;
  if(k>1.85)talla=0.;
 }else if(d.x<1.5){
  float k=t*d.z;celda=4.;
  talla=k<1.6?sin(k/1.6*3.1416):0.;
  espejo=mod(floor(TIME*9.),2.);
 }else if(d.x<2.5){celda=7.;espejo=mod(floor(TIME*7.+d.y*9.),2.);talla=.82+.18*sin(TIME*5.+d.y*30.);}
 else{celda=6.;espejo=step(.5,d.y);eje.z+=(t-.5)*d.w;talla=smoothstep(0.,.08,t)*(1.-smoothstep(.92,1.,t));eje.y+=.05*sin(TIME*1.4+d.y*20.);}
 vec2 v=CAMERA_POSITION_WORLD.xz-eje.xz;v/=max(length(v),.001);
 // El charco pintado ocupa el pie de la lámina: queda bajo la superficie.
 float alto=lado*(d.x>.5&&d.x<1.5?talla:sqrt(talla));
 mundo=eje+vec3(v.y,0.,-v.x)*(UV.x-.5)*lado*(d.x>.5&&d.x<1.5?.55+.45*talla:talla)+vec3(0.,(1.-UV.y)*alto-(celda>5.5&&celda<6.5?.05:.115)*lado,0.);
 VERTEX=(VIEW_MATRIX*vec4(mundo,1.)).xyz;NORMAL=vec3(0.,0.,1.);
}
void fragment(){
 vec2 uv=UV;if(espejo>.5)uv.x=1.-uv.x;
 vec4 c=texture(hoja,(uv+vec2(mod(celda,4.),floor(celda/4.)))/vec2(4.,2.));
 if(c.a<.45)discard;
 ALBEDO=mix(c.rgb*1.12,horizonte,smoothstep(.55,.98,distance(CAMERA_POSITION_WORLD,mundo)/alcance));
}
