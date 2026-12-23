# Plataformas de impulso en Arcade

**Fecha** · 2026-12-23
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Cinco plataformas al estilo de los jump pads de Quake permiten saltar por encima de los grupos de infectados sin pulsar salto. El ánimo es arcade: disco metálico bajo con anillos animados cian/naranja y doble flecha que señala la dirección de salida. El jugador despega con impulso inicial 12,8 m/s vertical y 8,5 m/s horizontal, conserva control aéreo y dispone de 2,2 segundos de enfriamiento antes de otro impulso.

Las plataformas se seleccionan de forma determinista entre puntos de la componente navegable de Arcade, separadas al menos 13 m entre sí y 4 m del nacimiento. Se comprueba la trayectoria con el mapa de colisiones desde el centro y cuatro puntos periféricos, así como suelo libre en el aterrizaje. No modifica la ciudad, las fachadas ni el modo Historia.

## Dónde está

- `noche/arcade/impulsos.gd`: selección, impulso, control aéreo y presentación.
- `noche/arcade/impulso.gdshader`: anillos luminosos y decoración animada sin focos añadidos.
- `noche/partida.gd`: integración en la simulación autoritativa exclusiva de Arcade; `sim.impulsos.montar(city)` monta los discos de forma idempotente.
- `tools/prueba_impulsos_arcade.gd`: prueba real de los cinco saltos.

## Cómo comprobarlo

Ejecutar `godot --headless --path . --script res://tools/prueba_impulsos_arcade.gd -- --arcade` desde el proyecto. En Godot 4.7.2 macOS se comprobaron los cinco vuelos, aproximadamente 3,70 m de altura, 10,06 m de desplazamiento y 71 ticks a 60 Hz cada uno; aterrizaje libre, cooldown, nacimiento seguro y control lateral aéreo: cero fallos. También se comprobó visualmente en Forward+ con captura real desde la calle, verificando el sentido de las flechas. Pendiente evaluación manual de combate intensivo y rendimiento en Steam Deck.

## Al integrar

El modo Historia no activa las plataformas. Son visuales y se disparan por proximidad, sin colliders nuevos ni modificaciones de navegación. El montaje se ejecuta tras la construcción de la ciudad y cada reinicio de partida.
