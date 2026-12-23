# Paloma infernal: vuelo, ataque, dolor y cenizas propios

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Se extraen las dos hojas de referencia de Sebastián (1152 × 1536 cada una) como 46 PNG RGBA. No se reutiliza ninguna criatura de Doom. Se conservan las ocho vistas de vuelo y sus cuatro fases reales; el recorte usa la posición del torso y la base anatómica de las patas, no la altura variable de las alas. Las alas mantienen su envergadura (127–160 px de ancho en vuelo), y el humo, fuego y contorno se descontaminan del blanco.

- Vuelo: 32 dibujos, ocho direcciones × cuatro fases.
- Disparo: cinco cuadros reales tres cuartos. La fase A3 contiene fuego del pico y corresponde al disparo; lado izquierdo reflejado, y las vistas frontal/posterior que no tienen ataque propio dibujado mantienen el vuelo de su dirección, sin afirmar que son poses de ataque frontal.
- Dolor: tres dibujos originales frontal, lateral y trasero; cada vista elige la reacción más coherente. Una pose original de recuperación sirve de reposo opcional.
- Muerte: cinco etapas de ave cayendo, suelo, cadáver, combustión y cenizas. Se omite la viñeta penúltima de la hoja porque presenta una figura humanoide ajena a la paloma.

El manifiesto conserva el contrato de los demás demonios y la escala de referencia 112. Las hojas originales se guardan en la carpeta privada e ignorada de fuentes, sólo los PNG extraídos y su manifiesto forman parte del juego.

## Dónde está

- `tools/extraer_paloma_propia.gd`.
- `noche/arcade/recursos_propios/paloma.json` y `noche/arcade/recursos_propios/paloma/`.
- Fuentes privadas: `fuentes/paloma-marcha.jpg`, `fuentes/paloma-acciones.jpg`.

## Cómo comprobarlo

Godot 4.7.2 extrajo y validó los 46 PNG: formato RGBA, dimensiones acordes con manifiesto, anclas válidas, margen transparente y referencias de estados completas. Cero fallos. Las rejillas en fondo oscuro muestran vuelo y acciones sin halo blanco y sin la pose humanoide. Pruebas de integración headless y Metal sin fallos: 253 sprites propios de las cinco criaturas, aleteo aunque se detenga, altura de vuelo y caída antes de quedar en cenizas. La paloma aparece desde la oleada 3, es ligera y no se selecciona como jefe gigante.

## Al integrar

Sólo Arcade. El alias de la criatura es `paloma`; el vuelo y la altura del juego pertenecen al gestor de demonios, no se cambian por esta extracción. Se deben importar las nuevas texturas para su uso en exportación.
