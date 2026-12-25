# Equilibrio: disparar frena sin anular y el final no se queda sin munición

## Qué cambia y por qué

| Qué | Antes | Ahora |
|---|---|---|
| Ataques por minuto de un cofrade pegado al jugador, bajo fuego de fusil / escopeta / sin fuego | 0 / 0 / 17 | 8 / 11 / 17 |
| Daño de la pistola por bala de torso | 8 | 12 |
| Escopeta | casi todo su daño a 18 m | todo hasta 7 m, 45 % desde 20 m |
| Suministro de la horda | igual toda la partida | sube de la ola 13 a la 20, hasta casi el doble |
| Especies especiales | 28 % | 28 % hasta la ola 14, 46 % desde la 20 |
| Berserk | 15 s de puños obligados | cambiar de arma los suelta |

- **Firmeza.** Un demonio que no fuera jefe no llegaba a atacar si recibía un impacto cada 0,44 s o menos. Ahora el fuego lo retrasa, pero tras perder un ataque o aguantar 1,5 s de impactos puede terminar el siguiente, con su aviso completo.
- **Final de partida.** En una simulación de cuatro partidas, el disparo continuo necesario en las olas 18–20 baja de 230–300 s a unos 150 s, y el daño hecho con pistola pasa del 9–15 % a cero.
- **Daño recibido.** Un jugador simulado, quieto y disparando en las olas 6, 12 y 18, recibe entre un 23 % menos y lo mismo que antes.

Jefes, número de enemigos, vida, daño y duración de las olas no cambian. Historia tampoco.

## Dónde está

`noche/conducta.gd` (`firme`, `aguantar`), `noche/armas.gd` (daños y Berserk en `step`), `noche/arcade/botin_municion.gd` (`abundancia`), `noche/arcade/demonios.gd` (`frecuencia_especial`), `noche/arena.gd` y `noche/arcade/rueda_deck.gd`.

## Cómo comprobarlo

1. `godot --headless --path . --script res://tools/prueba_arcade_equilibrio.gd -- --centro --arcade --solo` debe terminar en `0 fallos`.
2. También `prueba_arcade_balance_armas`, `prueba_arcade_municion` y `prueba_arcade_berserk_ballesta`, actualizadas con los valores nuevos.
3. Pendiente: jugarlo. Los números salen de simulaciones, no de partidas de personas.

## Al integrar

Cada valor es una constante con nombre. Para volver atrás en uno solo basta con ella: `FIRMEZA` a 0 junto con `FUEGO_SEGUIDO` muy alto, `ARCADE_DANO_PISTOLA` a 8, `ESCOPETA_RESTO` a 1 o `ABUNDANCIA_OLA` a 0.
