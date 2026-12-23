# Separación y rodeo entre infectados vivos

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

La repulsión anterior era blanda y permitía que se atravesaran. Historia aplica ahora cápsulas con barrido de movimiento frente a los demás infectados vivos. Si la ruta directa está ocupada se busca un lado libre a corto alcance, con preferencia temporal para evitar oscilaciones. En un paso sin anchura se espera; las embestidas, retrocesos y empujones se detienen antes del contacto. Otro infectado también puede bloquear la línea de contacto de un ataque. Se mantiene la navegación estática, no se cambian Arcade ni cooperativo.

## Dónde está

noche/infectados/trafico.gd, noche/partida.gd, noche/infectados/mordisco.gd y tools/prueba_trafico_infectados.gd.

## Cómo comprobarlo

Godot 4.7.2 macOS: cuatro infectados en fila en una plaza real, 0 fallos, separación mínima 2,23 cm entre radios; desvío lateral 0,87 m, 118 evaluaciones de rodeo, distancia del tercero al jugador de 4,40 a 1,16 m. Embestida, línea de contacto y avance libre verificados. Combate Historia focal, 0 fallos. Vídeo real con esfera que indica la posición del jugador.
El recorrido automático completo con rodeo activo se detuvo cerca de plaza de España en (-42, 0, 99,39), sin balas (68 HP), con un sanitario a 0,85 m. Con la separación desactivada, el mismo recorrido llegó al embarque y conservó las dos aserciones heredadas conocidas. El recorrido automatizado no intenta rodear obstáculos cuando agota munición; falta comprobar ruta de evasión real y balance, no se afirma que la campaña esté verificada completa.

## Al integrar

Conservar la separación, controles de daño y navegación; no publicado/exportado. Probar calles angostas y Steam Deck manualmente.
