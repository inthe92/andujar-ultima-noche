# Derribo sin apariencia de flexión

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

La versión anterior parecía una flexión: los dos brazos amortiguaban coordinadamente y el descenso era lento. Ahora una pierna cede en torno a 0,33 segundos, la pelvis cae y gira hacia el costado lesionado en torno a 0,65 segundos, el brazo contrario se sacude y los brazos se desploman sin preparar el apoyo. Hay un pequeño rebote de contacto y pausa tendido. Para recuperarse, rueda hacia las rodillas y usa una sola mano. La secuencia dura 3,15 segundos. El nodo del personaje permanece vertical, la rotación es esquelética y conserva las longitudes de los huesos. Se mantienen los límites de navegación y el modo compacto cuando falta espacio lateral.

## Dónde está

- noche/infectados/reparto/personaje.gd: nuevas claves asimétricas, pérdida de equilibrio, contacto y recuperación.
- noche/infectados/mordisco.gd: duración, desplazamiento del volumen caído y comprobación lateral.
- tools/prueba_reacciones_localizadas.gd: tiempos de recuperación ajustados.

## Cómo comprobarlo

Godot 4.7.2 Forward+ Metal: prueba de reacciones 0 fallos, pelvis a 0,19 m en el suelo. Capturas de caída, suelo e incorporación revisadas. Animación grabada en plaza; pendiente valoración del jugador y prueba en Steam Deck. Es animación procedural, no ragdoll físico.

## Al integrar

Sustituye las claves de la nota anterior de caída articulada, conservando el resto de reacciones de combate. No publicado ni exportado.
