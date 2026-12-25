# Fuera el código de Arcade que no se ejecutaba

## Qué cambia y por qué

Nada cambia al jugar. Se quita lo que la auditoría encontró muerto:

- La doble arma (`arcade_dual`), que se desactivaba en cada paso, y su daño, gasto y cadencia.
- El multiplicador `arcade_ritmo`, que nada asignaba.
- `noche/arcade/hud_romero.gd`, un HUD anterior que el juego no cargaba. Solo lo copiaba la exportación web.
- La rama de Arcade en las cajas de cartuchos de Historia, que Arcade se saltaba. Tenía topes de 120 y 360 frente a los 96 y 210 reales: reactivada, coger munición la habría quitado.

Los topes son ahora `ARCADE_MAX_CARTUCHOS` y `ARCADE_MAX_BALAS`.

## Dónde está

`noche/armas.gd`, `noche/partida.gd`, `noche/arcade/` (`botin_municion.gd`, `pickups.gd`, `vista_brutal.gd`, `brutal_acciones.gd`, `checkpoint.gd`) y `tools/arcade_web/exportar.py`.

## Cómo comprobarlo

Las suites Arcade de `python3 tools/equipo.py`, en especial `arcade_acciones`, `arcade_ciclo_disparo`, `arcade_balance_armas` y `arcade_checkpoint`.

## Al integrar

El guardado sigue admitiendo 120 y 360 al leer para no rechazar partidas antiguas. Las ranuras sin uso (minigun, plasma, BFG) se quedan porque forman parte de ese formato.
