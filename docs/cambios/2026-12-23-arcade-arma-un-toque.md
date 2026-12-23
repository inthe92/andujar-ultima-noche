# Cambiar arma sin menú en móvil

## Qué cambia y por qué
Tocar ARMA en la barra inferior pasa inmediatamente a la siguiente arma desbloqueada y disponible, con vuelta circular. No abre pantallas, no pausa ni interrumpe otros dedos.

## Dónde está
`noche/tactil.gd`, `noche/arena.gd`, `noche/arcade/hud.gd`.

## Cómo comprobarlo
`tools/prueba_arcade_tactil.gd`: pistola única, desbloqueos, ciclo, toque mientras se mantienen movimiento y fuego, ausencia del selector.

## Al integrar
Se reutiliza el ciclo existente de armas. PC y mando conservan sus controles; no cambia el progreso ni los recursos de combate.
