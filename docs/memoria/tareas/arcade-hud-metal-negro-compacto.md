# Arcade: HUD compacto del arte metal negro

Responsable: Sebastián / asistencia de desarrollo. Rama `arcade/ultima-resaca`, base `50d287f`.

Estado: implementación y QA nativa terminados, pendiente de integración. Afecta exclusivamente a `noche/arcade/hud.gd`, `hud_metal.gd`, recortes `recursos_propios/hud_metal`, extractor y comprobación visual. No altera lógica de combate, historia o entrada; se coordina el borde real `bottom=h` con el cambio independiente de `vista_brutal.gd`.

Pruebas: `prueba_arcade_hud_metal.gd -- --arcade` en 4 proporciones, `prueba_arcade_vertical.gd -- --tactil` y `prueba_arcade_deck.gd -- --arcade --deck`, sin fallos de estas dos suites. Pendiente comprobar Steam Deck/iPhone reales.
