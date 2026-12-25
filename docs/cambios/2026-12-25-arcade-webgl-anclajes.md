# No enviar a dibujar los sprites invisibles de árboles y contenedores

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (9da88bd)

## Qué cambia y por qué

Árboles y contenedores conservan su sprite antiguo como anclaje, con un shader que solo hace `discard`. Era invisible, pero el motor lo dibujaba. En la web el compilador elimina la salida de color y WebGL rechaza cada llamada con `Active draw buffers with missing fragment shader outputs`, hasta llenar la consola en segundos y tapar otros avisos. No faltaba nada en pantalla. En partida el anclaje queda ahora con `layers = 0`, igual que ya hace `faroles.gd`, y no se envía. El editor lo mantiene igual.

## Dónde está

`noche/objetos/sustituto_atrezzo_3d.gd` (`_ready`) y una comprobación nueva en `tools/prueba_arbolado_y_contenedores_3d.gd`.

## Cómo comprobarlo

1. Exporta con `tools/arcade_web/exportar.py`, abre la web en Chromium y mira la consola en el menú y en partida.
2. Medido con Chromium y WebGL por software sobre la exportación 4.7.2: la web publicada llega al tope de 257 avisos y la nueva se queda en 4 de otro tipo. Suites arbolado, naranjos, noche, rendimiento y decoración con 0 fallos en Linux. No se ha medido en un móvil real.

## Al integrar

No cambia nodos, escalas, colisiones ni guardados. El script lo comparte Historia, donde el anclaje también era invisible.
