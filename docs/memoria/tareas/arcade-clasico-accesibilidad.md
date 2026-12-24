# Controles clásicos opcionales

**Estado:** implementado, pruebas headless táctil/Deck sin fallos.

- `noche/arcade/clasico.gd`: preferencia local y corrección vertical de disparo.
- `arena.gd`, `tactil.gd`, `arcade/hud.gd`, `partida.gd`: controles y vista solo cuando el modo está activado.
- `menu_principal.gd`: opción explícita en Ajustes.
- `tools/prueba_arcade_clasico.gd`: ejecutable con `--headless --path . --script res://tools/prueba_arcade_clasico.gd -- --centro --arcade --tactil --solo` y variante `--deck --deck-ventana` en lugar de `--tactil`.

Pendiente: sensación de juego en Steam Deck y teléfono físicos.
