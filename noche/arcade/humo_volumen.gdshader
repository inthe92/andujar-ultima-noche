shader_type fog;
// Humo dentro de la niebla del motor: lo alumbran los focos y lo cortan las sombras.
uniform sampler3D turbulencia : filter_linear, repeat_enable;
uniform float densidad = 1.0;
uniform float clase = 0.0; // 0 columna, 1 bruma del suelo, 2 nube suelta
uniform float fase = 0.0;
void fog(){
 vec3 p=UVW-0.5;
 if(clase<0.5){
  float h=UVW.y;vec2 q=p.xz*2.0-vec2(h*h*0.55,0.0);
  float g=texture(turbulencia,WORLD_POSITION*vec3(0.16,0.10,0.16)+vec3(fase,-TIME*0.17,0.0)).r;
  float f=texture(turbulencia,WORLD_POSITION*vec3(0.42,0.25,0.42)+vec3(0.0,-TIME*0.38,fase)).r;
  float a=0.22+0.50*h;
  DENSITY=densidad*exp(-dot(q,q)/(a*a))*smoothstep(0.30,0.72,g*0.6+f*0.4)*smoothstep(0.0,0.10,h)*(1.0-smoothstep(0.65,1.0,h));
  ALBEDO=vec3(0.34,0.30,0.31);
  EMISSION=vec3(1.0,0.22,0.03)*DENSITY*0.55*pow(1.0-h,6.0);
 }else if(clase<1.5){
  float g=texture(turbulencia,WORLD_POSITION*vec3(0.055,0.11,0.055)+vec3(TIME*0.020,0.0,TIME*0.008)).r;
  float f=texture(turbulencia,WORLD_POSITION*vec3(0.17,0.25,0.17)-vec3(TIME*0.034,TIME*0.010,0.0)).r;
  DENSITY=densidad*exp(-UVW.y*4.2)*smoothstep(0.30,0.74,g*0.62+f*0.38)*(1.0-smoothstep(0.36,0.5,max(abs(p.x),abs(p.z))));
  ALBEDO=vec3(0.62,0.50,0.50);
 }else{
  float f=texture(turbulencia,WORLD_POSITION*0.9+vec3(fase,-TIME*0.4,0.0)).r;
  DENSITY=densidad*(1.0-smoothstep(0.10,0.5,length(p)))*smoothstep(0.25,0.7,f);
  ALBEDO=vec3(0.60,0.56,0.54);
 }
}
