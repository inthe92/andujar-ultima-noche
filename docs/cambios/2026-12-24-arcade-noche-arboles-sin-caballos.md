# Arbolado nocturno menos luminoso y retirada de caballos de ambiente

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (6b81b30)

## Qué cambia y por qué

Tras probar la beta 4, Sebastián pidió que el arbolado no resaltara tanto respecto a la calle oscura y eliminar los caballos de ambiente. Se mantiene la misma hoja HD original y los 67 quads, tono sano 0,72 equivalente sRGB (ajustado a espacio lineal según renderizador). Sólo afecta la fase sana: el incendio, las brasas y los tocones conservan su propio arte y el pulso/temporizador existente. No hay nuevas luces ni texturas.

Se eliminan los ocho caballos decorativos (cuatro castaños y cuatro tordos) identificados mediante su grupo específico `caballo_3d`, antes de construir el índice espacial del mapa Arcade. El nodo completo se retira, no sólo se oculta el arte. Sus posiciones ya estaban libres de colisión, y se comprueba que las ocho huellas siguen libres. No se toca el enemigo Corcel del Infierno ni el mapa de Historia. Los once bancos (22 triángulos, un atlas) y 38 farolas 2D (76 triángulos) siguen intactos. Se deja de cargar el atlas de caballo decorativo en el gestor de decoración; los recursos permanecen disponibles para otras versiones.

## Dónde está

- `noche/arcade/naranjo_incendio.gdshader`, `noche/arcade/naranjos.gd`: tono nocturno sano.
- `noche/arcade/limpieza.gd`: retirada sólo de caballo decorativo antes del índice.
- `noche/arcade/decoracion_2d.gd`: mantiene únicamente sustitución de bancos.
- `tools/prueba_decoracion_2d.gd`, `tools/prueba_caballos_3d.gd`, `tools/prueba_arcade_noche_arboles.gd`: resultado Arcade y auditoría visual.

## Cómo comprobarlo

Godot 4.7.2 Apple M3. Antes del cambio, ocho caballos y ocho huellas libres; después, cero caballos y las mismas ocho huellas libres. Prueba de decoración y noche headless sin fallos; prueba gráfica real tanto OpenGL Compatibility como Metal Forward+, ambas sin fallos. Capturas del mismo punto/cámara en Ollerías con tono 1 y 0,72: la luminancia digital mediana de la región de copa seleccionada baja al 57,7 % y 56,7 % del control en Compatibility y Forward+, respectivamente. Se conserva detalle de hojas, frutos y tronco, y el incendio visual sigue llegando hasta tocón. No se ha medido FPS ni probado el hardware Steam Deck físico.

## Al integrar

Sólo Arcade. No se modifica la escena `centro.tscn`, ni Historia, enemigos, bancos, farolas, luz, icono, audio, HUD, controles ni cámara. Para auditar las ocho mallas históricas, ejecutar `tools/prueba_caballos_3d.gd -- --centro --visita`.
