shader_type sky;
// Una panorámica estática: una muestra de textura por píxel del fondo.
// Se conserva la iluminación del Environment; no se generan destellos con TIME.
uniform sampler2D panorama : source_color, filter_nearest, repeat_enable;
uniform float giro : hint_range(-1.,1.) = 0.;
uniform float brillo : hint_range(.3,1.3) = .92;
uniform vec3 horizonte : source_color = vec3(.105,.025,.027);
void sky(){
 vec3 d=normalize(EYEDIR);
 // Azimut envuelve en 360 y latitud se limita a media muestra para que
 // el polo superior/inferior no salte al borde vertical opuesto.
 float u=fract(atan(d.x,-d.z)/(2.*PI)+.5+giro);
 float margen=.5/float(textureSize(panorama,0).y);
 float v=clamp(acos(clamp(d.y,-1.,1.))/PI,margen,1.-margen);
 vec3 tinta=texture(panorama,vec2(u,v)).rgb*brillo;
 // Sólo aparece la imagen del firmamento por encima del horizonte real.
 // La geometría de Andújar sigue ocluyendo naturalmente el fondo.
 COLOR=mix(horizonte,tinta,smoothstep(-.055,.115,d.y));
}
