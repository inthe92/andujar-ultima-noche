# Confirmación audiovisual de combate arcade

## Qué cambia y por qué
Los impactos reales, críticos y bajas tienen ahora tres confirmaciones sonoras cortas y distintas, más una cruz animada que desaparece sola. El arma tiene un pequeño asentamiento visual y los sprites enemigos reaccionan hacia atrás de forma puramente cosmética. Los impactos aumentan el contador de partículas existente sin aumentar sus límites. Berserk también refuerza el contacto de motosierra/desbrozadora en táctil, sin cambiar la puntería ni los controles.

## Dónde está
`noche/arcade/feedback.gd`, `noche/noche.gd`, `noche/partida.gd`, `noche/arcade/resaca.gd`, `noche/arcade/vista_brutal.gd`. Tres PCM locales sintetizados al inicio y mezclador existente, confirmaciones con límite de frecuencia.

## Cómo comprobarlo
`godot --headless --path . --script tools/prueba_arcade_feedback.gd -- --centro --arcade --solo --tactil` comprueba aciertos, bajas, señal de presentación real, reinicio, audio corto, límite de sonido y yaw sin modificar.

## Al integrar
Sin nuevas texturas, nodos o luces. La campaña Historia no cambia. Falta prueba de sensaciones con un jugador real en iPhone.
