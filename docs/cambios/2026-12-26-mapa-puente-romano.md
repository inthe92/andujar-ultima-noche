# Mapa 2 del Arcade: el Puente Romano, lava nueva y cielo por capas

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

- **Puente Romano**, segundo mapa. Dos pisos jugables: el tablero, con un arco hundido por el que se baja, y las orillas bajo los arcos. Reconocible y simplificado, no a escala. Tiene sus veinte oleadas y su última crecida; el Santuario sigue siendo el cuarto y no se abre hasta completar los tres anteriores.
- **El Guadalquivir es lava.** Quema (9 cada medio segundo) y se sale andando; se cruza por el puente, el pontón, el azud y los vados.
- **Lava nueva en todos los mapas**, con láminas propias: corriente, costra, orilla quemada, burbujas y salpicaduras. Sustituye a la dibujada por fórmula.
- **Los demonios salen de la lava**: burbuja, reventón y salto a tierra, incluso al tablero. Donde no hay río salen de las grietas abiertas. Avisan casi un segundo y en el aire se les puede disparar; muertos en el aire caen a plomo. No cambian ni el número de enemigos ni la posición donde caen: sólo por dónde llegan.
- **Cielo por capas**: bóveda pintada, catorce nubarrones a la deriva (uno en espiral sobre el Cabezo y una calavera que se cuaja y se deshace), rayos con su trueno y la Sierra ardiendo alrededor. Sustituye a la panorámica única, que se veía pixelada y dejaba una franja negra en el horizonte.
- **El arma recoge la luz del sitio**: lava, piras, faroles, explosiones, su propio fogonazo y los rayos. Bajo los arcos se oscurece. Funciona también en la web.
- Ojos de buey en el suelo del puente y farolas de Ollerías en las orillas.

## Dónde está

- Mapa: `noche/arcade/puente.gd` (medidas y sitios) y `puente_obra.gd` (dibujo). Lo común con el Santuario pasa a `terreno.gd`.
- Lava: `mar_lava.gd`, `mar_lava.gdshader`, `lava_viva.gdshader`. Salidas de la lava: `caldera.gd`.
- Cielo: `cielo_infernal.*`, `cielo_capas.gd`, `cielo_nubes`, `cielo_rayo` y `cielo_sierra`. La tabla `NUBES` coloca cada nubarrón.
- Luz del arma: `luz_arma.gd` y `borde_canvas.gdshader`.
- Láminas: `tools/importar_puente.py`, `importar_lava.py`, `importar_cielo.py`, con lo compartido en `laminas.py`.

## Cómo comprobarlo

- Suites `arcade_puente`, `arcade_santuario`, `cielo_infernal` y la batería de `tools/equipo.py`.
- A mano: menú, elegir Puente Romano, acercarse al río y esperar a que salten; mirar al norte para ver el Cabezo; pasar con el arma junto a una pira.

## Al integrar

- Se retiran `cielo_infernal*.png`, `nubes_parallax*.png`, `humo_parallax.png` y `tools/preparar_cielo_infernal.gd`: ya no los usa nada. Siguen en el historial.
- El guardado apunta el mapa. Los guardados anteriores siguen abriendo la Plaza.
- En cooperativo, el salto viaja con cada demonio; anfitrión e invitado necesitan la misma versión.
- Pendiente de lámina propia: el hongo de la bomba.
