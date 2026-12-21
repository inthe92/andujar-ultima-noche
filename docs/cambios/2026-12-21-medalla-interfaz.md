# La medalla rota en el HUD y el inventario

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La salud se representa mediante una medalla agrietada con arco de vida y cifra. El HUD muestra la munición del arma y la reserva. El inventario presenta cada objeto con su ilustración y separa cartuchos y balas. Q y E o los botones laterales cambian de sección.

## Dónde está

`noche/interfaz.gd`, `inventario.gd`, `arena.gd`, `portada/mando.gd` y `medalla/`. Mesa, plata y objetos se han generado con apoyo de IA. Son ilustraciones de ficción. `tools/arte_inventario.gd` dibuja la escopeta y renderiza los modelos del proyecto para las cajas. `tools/sonidos_inventario.py` sintetiza papel y metal.

## Cómo comprobarlo

En Mac M3 se revisaron las capturas del inventario y los objetos. `godot --headless --script tools/prueba_medalla.gd --quit-after 140` verifica teclado y eventos de mando simulados. Buscar INTERFAZ OK.

## Al integrar

Conservar los márgenes de los atlas al editar las imágenes. Los modelos del mundo se mantienen. Falta prueba de mando físico.
