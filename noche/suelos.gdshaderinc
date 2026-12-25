// Reparto de piezas y desgaste comunes a los suelos mojado y seco del Centro.
// Columnas, filas, desfase de las filas impares y damero de la lámina (0 = sin piezas).
uniform vec4 piezas = vec4(0.);

float azar(vec2 q) {
 q = fract(q * vec2(.1031, .1130));
 q += dot(q, q.yx + 33.33);
 return fract((q.x + q.y) * q.x * 17.3);
}

// Cada pieza toma el dibujo de otra igual de la lámina: mismas juntas, distinto
// desgaste. Asfalto y césped, que no tienen juntas, cambian por manchas irregulares.
vec2 repartir(vec2 uv, sampler2D ruido) {
 if (piezas.x < .5) {
  vec2 onda = textureLod(ruido, uv * .37, 0.).rg - .5;
  vec2 zona = floor(uv * .8 + onda * .9);
  return uv + floor(vec2(azar(zona), azar(zona + 41.)) * 256.) / 256.;
 }
 float fila = floor(uv.y * piezas.y);
 vec2 pieza = vec2(floor(uv.x * piezas.x - piezas.z * mod(fila, 2.)), fila);
 vec2 salto = floor(vec2(azar(pieza), azar(pieza + 41.)) * piezas.xy);
 if (piezas.z > 0.) salto.y -= mod(salto.y, 2.);
 if (piezas.w > 0.) salto.x += mod(salto.x + salto.y, 2.);
 return uv + salto / piezas.xy;
}

// Mugre de paso a gran escala: ningún paño de plaza queda igual de limpio.
float mugre(float manchas) {
 return mix(.74, 1.12, smoothstep(.22, .70, manchas));
}
