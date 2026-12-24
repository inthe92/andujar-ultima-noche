# Granada lanzada con ocho poses giratorias de arte propio HD

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (f60720f)

## Qué cambia y por qué

Se sustituye la bola genérica del petardo en vuelo por ocho poses rotatorias originales de granada aportadas por Sebastián. Se suprime el fondo fucsia de la hoja JPEG mediante alfa descontaminado, incluidos los huecos de la anilla. La banda roja sirve como pivote estable del cuerpo. El atlas 768×384 (cuadrícula 4×2, celdas 192 px, 1,18 MB RGBA) se dibuja mediante el mismo sistema MultiMesh de otros objetos Arcade: cuatro plazas, una sola textura/lote, sin sombras dinámicas. El quad de 0,42 m muestra una granada de unos 0,30 m de tamaño aparente, igual que el diámetro anterior. El respaldo esférico sólo se usa si una instalación incompleta carece de la textura nueva.

La pose se selecciona con el tiempo de vuelo simulado `b.t` (16 poses/s, dos vueltas/s). No se emplea reloj de shader ni se altera la dirección. Redibujar sin avanzar la simulación mantiene la rotación y la posición, también cuando el remate congela el mundo. Se conserva el centro `b.p`, el fusible de 1,1 s, física, daño, radio, rebotes, consumo y el botón existente. No se toca el arma FPP ni otras acciones.

## Dónde está

- `noche/arcade/recursos_propios/granada_proyectil.png`: atlas transparente de ocho rotaciones.
- `noche/arcade/brutal_acciones.gd`: sólo preparación/render de `lanzadas` y selección visual `fase_granada`.
- `tools/importar_granada_proyectil.py`: extractor reproducible (Pillow, NumPy, SciPy), `python3 tools/importar_granada_proyectil.py <hoja-original.jpeg> noche/arcade/recursos_propios/granada_proyectil.png`.
- `tools/prueba_arcade_granada_proyectil.gd`: prueba real de G, vida, rotación, congelación, centro y detonación.

## Cómo comprobarlo

Godot 4.7.2 macOS Apple M3. Importación de recursos y prueba headless en escena real sin fallos: ocho poses, consumo, física y fusible originales, presupuesto de cuatro plazas, rotación que depende de la edad, inmovilidad cuando sólo se redibuja y desaparición al detonar.
Prueba gráfica real en OpenGL Compatibility y Metal Forward+: sin fallos, poses en vuelo visibles con banda roja y recorte limpio. El arte FPP del lanzamiento conserva su temporizador anterior; no se ha realineado respecto a la aparición física del proyectil, pues este cambio es únicamente su dibujo en el mundo.

## Al integrar

Sólo Arcade. El cambio no toca entradas, tiempos ni simulación; es compatible con cambios independientes de remate que congelen la edad simulada. Sin nuevas dependencias de ejecución (sólo Pillow/NumPy/SciPy para regenerar una textura desde el original).
