# Cada oleada acaba con un jefe grande

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
- Se reserva la última plaza del presupuesto de enemigos de cada oleada para un jefe: solo aparece tras derrotar a todos los normales. Si queda un escudo humano retenido, se termina su retención al llegar a ese punto para evitar bloquear la oleada.
- Jefes grandes (3,35–3,80 metros de altura visual y de impacto), con nombre y barra de vida persistente, dificultad creciente y ataques a distancia. Alternan enemigos propios y especies de Brutal Doom disponibles a ese nivel. Los Reyes de la Romería de olas 5/10 y los Cyberdemon de olas 15/20 se conservan como finales élite; sin los recursos locales quedan los cofrades gigantes. El jefe no puede ser utilizado como escudo y no se queda aturdido indefinidamente por impactos rápidos.
- Derrotar al jefe da puntos, créditos extra (250; 500 para élite), experiencia extra, curación de 8 y un premio recogible y munición física. La ola no concluye antes de su derrota. Se conservan el número total de enemigos y el límite de 36 simultáneos; las hordas normales terminan su aparición hacia 53 segundos en un ritmo ideal, dejando el tiempo final para el jefe. No se crean luces ni nuevos nodos por fotograma.

## Dónde está
`noche/arcade/director.gd`, `hud.gd`, `resaca.gd`, `brutal_acciones.gd`, `botin_municion.gd`, `noche/noche.gd`, `noche/conducta.gd` y pruebas de arsenal y resaca.

## Cómo comprobarlo
Con `Jugar.command`, limpiar una oleada y observar que la cuenta llega a 1 y aparece el jefe con su barra de vida. No se inicia la siguiente oleada hasta derrotarlo. Godot 4.7.2: dos oleadas completadas mediante ataques de la simulación, 39 bajas, prueba con cero fallos. Modelo de ejecución ideal de las veinte olas: 1206,25 s (20:06), 1249 bajas, un jefe a distancia al final de cada una, cuatro sectores comprados, diez armas; cero fallos, no equivale a partida humana medida. Prueba de resaca: jefe espera al normal, el último rehén no atasca la oleada, responde durante impactos continuos, lanza hacia un objetivo elevado, entrega recompensa y permite cerrar ola; cero fallos. Captura en Metal del Rey de la Romería con barra de vida, 3,45 m y 241 HP en ola 5. No se ha medido una partida humana completa ni una Steam Deck física.

## Al integrar
Solo Arcade, sin cambios de mapa ni del proyecto de terror original. Los aumentos de tamaño de sprites y los cambios de interrupción de ataques están limitados a la marca de jefe Arcade.
