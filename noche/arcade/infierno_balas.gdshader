shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Bala, su mancha en el suelo y la carga del jefe, en un solo lote y sin
// mezclas: el borde se recorta a píxel, como el resto del arte.
varying flat float clase;
varying flat float fase;
varying flat float papel;
void vertex(){
 clase=floor(INSTANCE_CUSTOM.x*8.0+0.5);
 fase=INSTANCE_CUSTOM.y;
 papel=INSTANCE_CUSTOM.z;
}
void fragment(){
 vec2 q=(floor(UV*18.0)+0.5)/18.0*2.0-1.0;
 float r=length(q);
 float a=atan(q.y,q.x);
 vec3 tono=clase<0.5?vec3(1.0,0.36,0.04):(clase<1.5?vec3(0.55,0.10,1.0):(clase<2.5?vec3(0.05,0.45,1.0):vec3(1.0,0.05,0.03)));
 if(papel>0.75){
  // Aro en el suelo, con hueco en medio.
  if(r>0.95||r<0.55)discard;
  ALBEDO=tono*0.75;
 }else{
  // Cada clase tiene también su silueta: se distinguen sin ver el color.
  float borde=0.88+0.07*sin(a*9.0+fase*18.85);
  if(clase>0.5&&clase<1.5)borde=0.74+0.22*step(0.35,abs(sin(a*2.0+fase*6.2832)));
  else if(clase>1.5&&clase<2.5)borde=1.10-0.40*abs(sin(a*2.0));
  if(papel>0.25){
   float raya=0.10+0.06*sin(a*12.0+fase*25.13);
   if(r>0.97||r<0.97-raya*1.8)discard;
   ALBEDO=tono*2.2;
  }else{
   if(r>borde)discard;
   float t=r/borde;
   vec3 c=t<0.30?vec3(1.0,0.97,0.88)*2.4:(t<0.52?mix(tono,vec3(1.0,0.86,0.45),0.55)*1.9:(t<0.82?tono*1.5:tono*0.10));
   if(clase>1.5&&clase<2.5&&t<0.52&&t>0.28)c=tono*0.25;
   ALBEDO=c;
  }
 }
}
