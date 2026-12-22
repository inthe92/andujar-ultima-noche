# Brisa ambiental de la ciudad y papeles sueltos
Rama: `codex/mountains-escritorio`.

## Qué cambia y por qué
El entorno ya no es estático: ráfagas suaves compartidas por los faldones de los toldos, 47 copas de árboles 3D y 14 papeles pequeños que se mueven y levantan unos centímetros en zonas peatonales. La dirección del viento coincide con la niebla rasante. No se crean luces, sistemas físicos ni se altera la dirección de la campaña.

## Dónde está
- `noche/ambiente/brisa_urbana.gdshaderinc` calcula ráfagas con fase mundial y amplitud moderada.
- `noche/toldos.gd/.gdshader` marca con alfa de vértice el anclaje de tela: bastidor y uniones fijos, pliegues bajos móviles, sin transparencia ni triángulos nuevos.
- `noche/objetos/luz_atrezzo_3d.gdshaderinc` y `sustituto_atrezzo_3d.gd` mueven únicamente el follaje (maderas y contenedores fijos).
- `noche/ambiente/papeles_viento.gd/.gdshader`, inventario en `centro.gd`, integración en `arquitectura.gd`: 14 recortes con base sobre la cota real del pavimento, 56 triángulos, 11 lotes, sin colisión. Desplazamiento acotado y desactivación progresiva a distancia.

## Cómo comprobarlo
`godot --headless --path . --script res://tools/prueba_pulido_atmosfera.gd -- --centro --visita`: 47 copas, 14 papeles, pesos de vértice anclados/intermedios/libres, cero fallos. Mismo test en Mac Metal Forward+: 0 fallos; capturas de la tela y dos instantes del mismo papel muestran el desplazamiento sin sacar el objeto de la acera. `prueba_toldos_3d.gd`: 0 fallos, altura libre original. Prueba de iluminación del atrezzo y ruta de Historia: 0 fallos.

## Al integrar
Sincronización remota pendiente; última revisión conocida f591493. Preservar el resto de ajustes, el registro de huellas de toldos y la iluminación existente. No medido en Steam Deck.
