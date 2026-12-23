# Los coches de Andújar son plataformas de parkour

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Los coches, furgonetas y ambulancias conservan su ubicación y su modelo original. En Arcade dejan de tener una caja alta e indivisible: ahora el índice espacial incluye el capó, la carrocería, parabrisas escalonados y el techo de acuerdo con las dimensiones de los cinco modelos. Se puede saltar al capó, saltar nuevamente a la cubierta y descender por gravedad, o encadenar saltos entre vehículos próximos. Se conserva la huella de obstáculo al nivel de la calle para que el jugador y los enemigos no atraviesen los coches a pie. El salto de Arcade sube de 7,65 a 8,75 m/s de impulso (altura comprobada 1,71 m), y se mejora la dirección y frenada en el aire. El impulso Quake sigue igual. No se crean geometrías ni luces nuevas, solo cajas analíticas agrupadas en el índice espacial existente.

## Dónde está
`noche/centro.gd`, `noche/arena.gd`, `noche/partida.gd`, `noche/marcha.gd`, `tools/prueba_arcade_vehiculos.gd`.

## Cómo comprobarlo
Abrir Jugar.command. Correr a un vehículo y saltar a su capó; desde allí saltar al techo y salir. La prueba Godot 4.7.2 registra 36 vehículos y 35 superficies de capó y techo despejadas. Se probó la subida real en dos saltos y bajada por gravedad en los cinco tipos (coche rojo, policía, furgoneta, ambulancia, ambulancia siniestrada), sin fallos. El vehículo restante tiene una interferencia de escena: no se ha movido para conservar la composición de la ciudad.

## Al integrar
Solo Arcade, sin modificación del escenario original ni de Historia. Los cinco modelos conservan sus posiciones y materiales. La medición de FPS físicos en Steam Deck sigue pendiente.
