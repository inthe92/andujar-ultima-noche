// Ráfagas coherentes con la dirección de la niebla rasante. No hay
// física ni nuevos nodos: el movimiento vive en el vértice de cada malla.
vec3 brisa_urbana(vec3 p,float t){
 float fase=p.x*.51+p.z*.27;
 float frente=sin(fase-t*.87);
 float rafaga=.34+.66*pow(.5+.5*sin(t*.58-fase*.24),3.);
 float tela=.65*frente+.35*sin(t*3.3+fase*2.7+p.y*.46);
 return vec3(.91*tela,.24*sin(t*2.14-fase),.42*tela)*rafaga;
}
