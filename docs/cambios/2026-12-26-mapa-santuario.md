# Mapa del Santuario y elección de mapa

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Llega el primer mapa nuevo del Arcade: el **Santuario de la Virgen de la Cabeza** sobre su cerro, en ruinas y rodeado de lava. Es el **cuarto mapa** y está **bloqueado hasta completar los tres anteriores**. Ahora mismo sólo se puede jugar el primero, la Plaza de España; el segundo y el tercero aparecen como próximamente, así que el Santuario se ve en el menú pero nadie puede abrirlo todavía.

- **Nueva partida pide mapa.** Cuatro carteles en orden, con candado y un rombo por cada mapa completado. Lo completado se guarda en el aparato. Quien ya había ganado antes en la ciudad la tiene completada.
- **Cada mapa trae sus veinte oleadas** y dura toda la partida. Continuar abre el mapa en el que se guardó. En cooperativo elige quien crea la partida, entre los que tenga abiertos; el invitado carga el mismo.
- **El cerro no es una maqueta a escala.** Guarda lo que se reconoce: plaza con casas de cofradías, arco, calzada, explanada con la fachada y su espadaña, campamento de carretas, carretera en curva, Virgen de la Paz y cornisa sobre la lava. Tres subidas, cinco saltos largos y cinco propulsores.
- **La iglesia se recorre.** Bóveda de cañón reventada, capillas con retablo, murales, lámpara de rueda, reja y altar mayor. Dos capillas están abiertas a la calle. La **última misa** se juega ahí, sin techo y con el cerro abierto.
- **Cuestas.** Es el primer suelo del Arcade que no es plano: jugador, horda, sangre, bomba y grietas siguen la cota del terreno.

La Plaza de España no cambia: mismas calles, armas, tejados y San Miguel.

## Dónde está

- `noche/arcade/mapas.gd`: lista de mapas, candado y progreso.
- `noche/arcade/santuario.gd`: suelo, choques, visión, caminos y tablas con cada sitio. `noche/arcade/santuario_obra.gd` y sus sombreadores lo dibujan leyendo esas tablas.
- `noche/arcade/santuario/`: texturas. `tools/importar_santuario.py` las rehace desde las láminas.
- `noche/arena.gd`: `cambiar_mapa`, `vestir_mapa` y `entrar_ruina`. La ciudad sigue cargada y se oculta.
- `director.gd`: `al_aire` y `bajo_techo()`. Lo que dependía de estar encerrado en San Miguel pregunta por el techo, no por la oleada final.
- `checkpoint.gd`: clave opcional `mapa`; sin ella, el guardado es de la ciudad. `coop.gd` sube a la versión 2.

## Cómo comprobarlo

- `tools/prueba_arcade_santuario.gd`: candado y progreso, carteles en cuatro tamaños, sitios al alcance, saltos, cuestas, horda, bomba, guardado por mapa, última misa y vuelta a la ciudad.
- `tools/arcade_web/prueba_navegador.cjs` pulsa ahora los botones de verdad: antes tocaba en vacío y nunca empezaba la partida.
- Para jugarlo sin completar los otros, se arranca el juego con `--mapas-abiertos`.

## Al integrar

- Al terminar los mapas 2 y 3, basta con darles `id`, nombre y lema en `Mapas.ORDEN` y enseñar a `cambiar_mapa` a levantarlos.
- No renombrar `plaza` ni `santuario`: están en los guardados y en el progreso.
- Un nivel nuevo debe ofrecer lo mismo que `santuario.gd`: `surface`, `blocked`, `slide`, `visible`, `waypoint`, `nodes`, `tejados`, `cells` y sus tablas de sitios.
