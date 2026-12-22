// Los cinco apliques comparten coordenadas reales de emisión y orientación.
// Se calcula también en los materiales unshaded del casco antiguo.
uniform vec4 focos_misa[5];
uniform vec3 direccion_misa=vec3(0.,-1.,0.);
uniform float intensidad_misa : hint_range(0.,1.)=0.;
vec3 luz_apliques_misa(vec3 p,vec3 normal){
 if(intensidad_misa<.001 || abs(p.y-2.95)>1.30 || distance(p.xz,focos_misa[2].xz)>3.20)return vec3(0.);
 float brillo=0.;
 for(int i=0;i<5;i++){
  vec3 d=p-focos_misa[i].xyz;
  float r=length(d);
  vec3 ray=d/max(r,.025);
  float cono=smoothstep(.57,.87,dot(ray,direccion_misa));
  float alcance=(1.-smoothstep(.25,1.45,r))/(1.+2.7*r*r);
  brillo+=focos_misa[i].w*cono*alcance*(.22+.78*abs(dot(normal,-ray)));
 }
 return vec3(1.,.72,.42)*brillo*intensidad_misa;
}
