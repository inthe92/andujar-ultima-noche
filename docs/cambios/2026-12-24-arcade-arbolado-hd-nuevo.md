# Arbolado urbano HD original de cuatro especies y sus incendios

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (979508d)

## Qué cambia y por qué

Se sustituyen los antiguos sprites de árbol en Arcade por las tres hojas RGBA originales aportadas por Sebastián: naranjo, plátano de sombra, almez y jacaranda. Conservan su proporción, altura de mapa, anclaje en el centro del tronco, variación por escala y ligero movimiento de copa. Las hojas se recortan por componentes alfa, sin fondo gris, halos, cuadros vecinos ni reconstrucción de arte. No se toca el atlas de Historia.

Cada especie dispone de cuatro poses auténticas: sano, incendio, calcinado y tocón. Los tres pasos temporales de llamas comparten su única pose original con el pulso visual existente; no se inventan fases adicionales. Los tiempos previos 2,2/2,7/2,9/3,8 s y el límite de seis incendios simultáneos se conservan. Ahora almez y jacaranda también pueden mostrar los incendios visuales, pues tienen su propia hoja compatible. No se añaden daño, luz, colisión, propagación automática ni sombras dinámicas.

La geometría de arbolado visible permanece en 67 quads (134 triángulos) y pasa de dos lotes a uno. Son dos texturas RGBA HD (15,24 MB descomprimidas, aproximadamente 2,5 MB PNG), frente al coste menor de los atlas anteriores. Es un incremento de memoria de texturas deliberado para mejorar nitidez; FPS y memoria total en dispositivo objetivo pendientes. Las mallas ocultas originales permanecen residentes para restaurar el mapa y sus marcadores sin riesgo.

## Dónde está

- `noche/arcade/recursos_propios/ArboladoUrbanoHD.png` (1920×1280, referencia 448 px) y `ArboladoCenizasHD.png` (1408×960, referencia 320 px), cuatro columnas por dos filas.
- `noche/arcade/naranjos.gd`, `naranjo_incendio.gdshader`: gestor único de 67 ejemplares y selección de especie/pose a partir de dos atlas.
- `tools/importar_arbolado_hd.py`: extractor reproducible (Pillow, NumPy y SciPy). Uso: `python3 tools/importar_arbolado_hd.py --sanos <hoja-sana.png> --llamas <hoja-llamas.png> --cenizas <hoja-cenizas.png> --salida noche/arcade/recursos_propios/ArboladoUrbanoHD.png --salida-cenizas noche/arcade/recursos_propios/ArboladoCenizasHD.png`. Las tres hojas fuente se conservan en la colección original, no se incorporan al juego.
- `tools/prueba_arcade_naranjos.gd`: prueba real de las cuatro especies, fases, conteo, colisión, alcorques y reinicio.

## Cómo comprobarlo

Godot 4.7.2 macOS Apple M3. `--headless --path . --editor --import` ejecutado, luego `--headless --path . --script res://tools/prueba_arcade_naranjos.gd`: 0 fallos, cuatro especies (42/5/14/6), todos los estados, seis incendios máximos, colisiones y restauración en reinicio sin cambios.
También se ejecutó prueba gráfica real Metal Forward+ a 960×540: 0 fallos, capturas de las cuatro especies en sus cuatro poses, revisadas visualmente en Ollerías y Plaza de la Constitución. Los calcinados son ramas oscuras por diseño, los tocones coinciden con el punto de apoyo.

## Al integrar

Sólo Arcade. No se toca Historia, escenas de árboles, otra decoración, luces, mapa, icono, audio ni la simulación. Se mantienen los antiguos recursos para otros trabajos y el atlas nuevo se usa exclusivamente desde el gestor Arcade. La separación de las dos texturas permite conservar resolución alta del árbol sano y una resolución más contenida para los estados finales.
