# Sangre que mancha paredes y suelo

## Qué cambia y por qué
La sangre era un dibujo que se apagaba en medio segundo. Ahora se queda:

- **Fachadas**: cada herida lanza sangre en la dirección del disparo. Si hay una pared a menos de cinco metros, la mancha, y parte chorrea despacio hacia abajo.
- **Suelo**: charcos que se extienden bajo cada baja, rastros y goteo.
- **Aire**: gotas que saltan y caen.
- Más cantidad en remates, explosiones y golpes fuertes. Quien arde no sangra.

Las manchas no caducan: la más vieja deja sitio a la nueva. Una partida nueva empieza con la ciudad limpia.

## Dónde está
`noche/arcade/sangre.gd` y `.gdshader`; lámina propia en `recursos_propios/sangre.png`. `noche/impactos.gd` avisa de heridas, bajas y remates.

Las manchas reciben la misma luz que la pared. No salen por las esquinas, ni por encima del muro, ni bajo el suelo. Coches, árboles y pilares paran la sangre sin mancharse, porque su dibujo no coincide con su caja.

## Cómo comprobarlo
`tools/prueba_arcade_sangre.gd`. `prueba_fragmentos_demonios` comprueba ahora la sangre nueva.

## Al integrar
Sólo Arcade; Historia conserva sus manchas. Presupuesto fijo: 240 manchas y 84 gotas (110 y 36 en móvil), en dos lotes, y seis paredes consultadas por fotograma como mucho. Los fragmentos y cadáveres siguen con sus límites.
