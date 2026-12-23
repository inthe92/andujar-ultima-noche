# Arcade · presupuesto de render para móvil

**Rama:** `arcade/ultima-resaca`.

## Qué cambia y por qué
El usuario quiere partidas móviles rápidas y satisfactorias. Se acota únicamente el lienzo táctil web a 480 px de lado corto y 960 de largo. En el caso horizontal de zona segura 762×393, pasa de 1047×540 a 931×480, un 21% menos de píxeles. En pantalla sin márgenes de proporción larga, el ahorro es mayor. La escala lógica del HUD conserva botones y texto accesibles.

Las salpicaduras decorativas del móvil se limitan a 24 partículas y 20 marcas persistentes frente a 48 y 36 de escritorio, y se acota su distancia de visión. Su tamaño de ráfaga disminuye. No se suprimen las secuencias originales de muerte, las cenizas, los enemigos ni los efectos de disparo. Se mantienen los 36 cuerpos animables y 16 cenizas persistentes.

## Dónde está
`tools/arcade_web/arranque.js`, `tools/arcade_web/prueba_carga.mjs`, `noche/impactos.gd`, `noche/noche.gd` y `noche/arena.gd`.

## Cómo comprobarlo
La prueba de arranque web comprueba el lienzo al girar y las zonas seguras. `tools/prueba_arcade_tactil.gd` comprueba el perfil móvil y dispara 200 eventos visuales simulados para validar los límites. El test de muertes sigue comprobando todas las fases reales. PC y mando conservan los límites originales.

## Al integrar
Los límites de píxeles y partículas son una reducción medible de carga, no una medición de FPS en hardware móvil. No se modifican las mecánicas, créditos, niveles, armas ni enemigos. El juego original de terror sigue intacto.
