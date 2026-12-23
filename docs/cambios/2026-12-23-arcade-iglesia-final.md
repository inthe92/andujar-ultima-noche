# La última misa: oleada final dentro de San Miguel

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
La campaña mantiene el recorrido de Ollerías al Ayuntamiento y sus cuatro accesos. Tras limpiar la oleada 19, hay una tregua para desbloquear la ruta y alcanzar el Ayuntamiento; las oleadas no reinician ni duplican premios mientras espera. Al llegar a la Plaza de España con los cuatro accesos abiertos, la oleada 20 empieza sin menú ni carga de una partida nueva dentro de la iglesia de San Miguel. Se conservan las armas, mejoras, XP, créditos y puntuación, con unas cajas de munición de acogida. Tras vencer a la Señora de las Brasas al final de la horda aparece la pantalla de victoria habitual; la opción de infinito mantiene el combate en San Miguel, y repetir devuelve al jugador a Ollerías.

La iglesia reutiliza la escena original y sus bancos y pilares. Cámara, mando, teclado, HUD y simulación de Arcade siguen activos. Colisiones y navegación se obtienen de las cajas originales de la iglesia, sin laberintos ni dependencias. Se desactiva el controlador de visita sólo en esta instancia. Hay 425 nodos alcanzables. Las luces no proyectan sombras, se ocultan la mitad de las luces de velas y se desactiva niebla y glow del ambiente interior. La ubicación está separada de la ciudad y ésta queda fuera del frustum.

## Dónde está
`noche/arcade/iglesia_final.gd` (adaptador de nivel y montaje), `noche/arcade/director.gd` (progresión), `noche/arena.gd` (transición y reinicio), `noche/arcade/zonas.gd` y `hud.gd` (anuncios de la última misa). `SanMiguel.tscn`, sus shaders y visita turística no se modifican. Recursos incluidos por export all_resources; la escena se renderiza con Compatibility.

## Cómo comprobarlo
`godot --headless --path . --script tools/prueba_arcade_iglesia.gd -- --arcade --solo` prueba accesos reales por E, espera de ruta, transición, inventario/XP, colisiones y visibilidad, horda con simulación real y disparo, muerte/caída/cenizas, jefe después de las hordas, victoria, infinito y reinicio. Registrada en `tools/equipo.py`. En Godot 4.5.1 headless y OpenGL 4.1 Compatibility sobre Apple M3: 0 fallos; captura gráfica `/tmp/arcade-iglesia-final.png`. Arsenal completo: 0 fallos, 20 oleadas, 1249 bajas, 1206,5 s en el modelo ideal acelerado (no es duración de partida humana). Prueba física en Steam Deck y móvil web pendiente; la captura de la prueba no mide FPS reales.

## Al integrar
Incluye el nuevo script y su UID y la prueba. No copiar los cambios de metadatos de importación generados en el worktree temporal; no se modifican recursos ni reglas de Historia. Lanzar las pruebas con la revisión de Godot del proyecto y verificar el export web después de integrar.
