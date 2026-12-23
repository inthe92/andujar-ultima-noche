# Objetivo 120 FPS en Arcade: efectos simplificados y memoria acotada

**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita medir los efectos más caros y eliminarlos para jugar a 120 FPS o más. En el Mac M3, resolución de salida 1280×720, la medición presentada en pantalla quedaba alrededor de 16,7 ms pese a desactivar VSync (panel de 60 Hz), y Metal no expuso contador de GPU. Se comparó por ello una escena real de 17 enemigos mediante render sin presentar, sincronización y lectura de textura; esta métrica incluye el coste de lectura, no es FPS de juego garantizado.

| Zona | Base | Sin sombras | Sin focos | Sin bloom | Sin reflejos cristal | Sin suelo mojado |
|---|---:|---:|---:|---:|---:|---:|
| Plaza | 10,50 ms | 9,47 | 9,81 | 8,23 | 7,17 | 8,52 |
| Ollerías | 11,17 ms (repetición 8,80) | 10,52 | 8,64 | 9,04 | 10,24 | 9,32 |

Por dispersión temporal, se prioriza el ahorro combinado y no una clasificación exacta. Se eliminan las dos capas de niebla (ya desactivadas), bloom, halos, focos reales/sombras, reflejos e interiores de escaparate, charcos y material húmedo, oscilación de red por fotograma y las columnas de humo/destellos del asedio. Se mantiene una iluminación precalculada estática. 45 fuegos de volumen se sustituyen por un atlas retro de 12 fotogramas, sin partículas del fuego ni raymarch; el suelo usa un shader seco simple. Se conservan modelos 3D urbanos, árboles, señalización y luces visibles. Resolución 3D 75% (960×540 para salida 1280×720), UI nativa, atlas de sombras 512 y FPS sin límite. Contador FPS en HUD.

**Acumulación en partidas largas:** antes, simular 200 bajas dejaba 650 restos permanentes y 144 partículas, 794 nodos. Ahora se reutilizan 36 restos y 48 partículas, 84 nodos totales (89% menos), y se limpian los identificadores antiguos. Se conserva un cadáver retro, mancha y feedback breve, sin fragmentos costosos acumulados. Tiempo CPU de generar los 200 eventos: 45,77 → 30,82 ms en una medición sintética.

## Dónde está
- `project.godot`, `noche/centro.tscn`, `noche/ambiente/atmosfera.tres`, `noche/ambiente/dispersion.gd`, `noche/ambiente/asedio.gd`, `noche/arena.gd`.
- `noche/arcade/pavimento_seco.gdshader`, `noche/arcade/fuego_pixels.gdshader`, `FuegoPixels.png`, `tools/atlas_fuego_arcade.gd`, `noche/objetos/Hoguera.tscn`, `hoguera_volumen.gd`.
- `noche/impactos.gd`, `noche/noche.gd`, `noche/arcade/hud.gd`.
- `tools/prueba_arcade_rendimiento.gd`, `tools/medir_arcade_render.gd`, verificador de equipo.

## Cómo comprobarlo
Godot 4.7.2 Metal, render sincronizado sin presentar a escala 75%, mediana **7,28 ms Plaza / 5,79 ms Ollerías**; ambas dentro del presupuesto de render de 8,33 ms de 120 FPS. P95 11,16 y 13,61 ms (incluye lectura de textura). Una comparación adicional de las columnas transparentes del asedio dio 7,55→6,65→7,48 ms en Plaza al ocultar/restaurar humo y 15 draw calls menos; Ollerías mostró variación. Simulación de 36 infectados vivos: mediana CPU 0,803 ms, p95 0,932 ms, preparación visual CPU mediana 0,194 ms. Estas cifras no equivalen a 120 FPS sostenidos en todo el juego ni a medición física Steam Deck; se comprueba rendimiento real con hardware de pantalla capaz. Prueba funcional de rendimiento 0 fallos y verificación de capturas a 1280×720.

## Al integrar
Solo Arcade. No se toca la dirección artística del survival horror. Mantener el límite de efectos para olas infinitas y no reintroducir efectos caros si se busca 120 FPS.
