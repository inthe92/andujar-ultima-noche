# Flujo de arena y comienzo
## Qué cambia y por qué
El arranque estaba junto a atrezo y una zona estrecha. Se midieron localmente nodos del mundo ficticio del juego, libertad de movimiento, distancia y visibilidad de la primera recogida. En Ollerías la posición elegida mejora el radio libre de ~0,5 a 4 m y las direcciones libres de 6 a 11 de 12, conserva primera escopeta a ~11,7 m y la cámara la presenta desde el inicio. Se retiran diez vehículos redundantes agrupados o en extremos sin recorrido útil; uno se mueve a una zona abierta como plataforma. Se mantienen 26 vehículos de los cinco tipos y los cinco impulsos. La navegación conectada pasó de 1993 a 2023 nodos.
## Dónde está
`noche/arcade/limpieza.gd`, `director.gd` y orientación inicial en `arena.gd`; no se altera `centro.tscn` ni los elementos arquitectónicos compartidos con Historia. Las recogidas siguen separadas.
## Cómo comprobarlo
`tools/prueba_arcade_arena_inicio.gd`, vehículos, zonas, oleadas y hordas cercanas. Repetir una partida en modo táctil; valorar si el primer arma se reconoce sin textos de tutorial y si los coches conservados aportan movimiento vertical.
## Al integrar
Principios consultados: [Romero comenta el primer mapa DOOM](https://www.doublefine.com/dftv/devs-play-doom-part-2-hangar-map-1), [guía de nivel de los autores de Challenge ProMode para Quake III](https://www.cpma-news.org/guides/content/leveldesign), [blockout de niveles de Epic](https://dev.epicgames.com/documentation/unreal-engine/designer-01-project-setup-and-level-blockout-in-unreal-engine). Adaptados a juego arcade de monstruos ficticios: espacio legible, alternativas de movimiento, plataformas útiles; no se copian mapas ni recursos de terceros.

## Propulsores
Cinco plataformas separadas al menos 19 m en el mapa ficticio, al margen de las recogidas y del inicio. Cada posición se valida contra la red conectada; las pruebas contabilizan respectivamente 4, 6, 9, 11 y 11 de 12 direcciones de aterrizaje válidas. El salto mantiene la dirección del movimiento del jugador y permite elegir el recorrido, sin obligarle a una trayectoria fija. No se añaden efectos gráficos.
