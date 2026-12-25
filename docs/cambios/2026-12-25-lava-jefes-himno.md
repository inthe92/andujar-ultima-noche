# Lava en el suelo, jefes más duros y el himno

**Fecha:** 25-12-2026 · **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

- **Grietas de lava.** Cada oleada raja el suelo cerca de quien pelea. La grieta se marca 1,7 segundos, se abre y quema si la pisas. Se salta, se cruza rodando o se rodea. Hay dos en la primera oleada y hasta ocho en las últimas. Se enfrían al limpiar la oleada o si te alejas. Nunca nacen bajo los pies ni tapan armas, cofres, barriles o subidas. A los demonios no les afectan.
- **Jefes más duros.** Descansan menos entre lluvias, sus balas van más rápidas y pegan más, tienen más vida y pasan menos tiempo tumbados. Al levantarse contestan enseguida. Desde la oleada 5, cada figura lleva encima tiros dirigidos a donde estás.
- **Demonios corrientes.** Desde la oleada 3, mientras no ha salido el jefe, algún tirador suelta una figura corta. Va uno cada vez y siempre avisa.
- **Botiquines invisibles, fuera.** En Arcade las bajas dejaban botiquines que no se dibujaban y curaban al pasar por encima. Quedan los que se ven: cofres, suministros, remates y mejoras. Historia no cambia.
- **Himno.** El himno de la romería en metal suena con los grandes jefes (oleadas 5, 10, 15 y 20) y en la iglesia. Las tres pistas de siempre se reparten el resto.

## Dónde está

- `noche/arcade/grietas.gd` y `grietas.gdshader`. Luz nativa en `luces_nativas.gd`; copia al invitado en `espejo.gd` y `coop.gd`.
- `noche/arcade/infierno_balas.gd`, `recetas_jefes.gd` (`punteria` y `tropa`), `director.gd` (`coronar`), `resaca.gd` y `leyendas.gd`.
- `noche/partida.gd`: `drop_loot` ya no se llama en Arcade.
- `noche/arcade/banda_sonora.gd` y `noche/arcade/musica/himno.ogg`.

## Cómo comprobarlo

- `prueba_arcade_grietas.gd`: aviso, daño, salto, esquive, sitios válidos, cierre, cooperativo, botiquines e himno.
- `prueba_arcade_infierno.gd`: un piloto juega todas las figuras. Quieto recibe 4.612 de daño; moviéndose, 57. Antes eran 2.056 y 11.

## Al integrar

El himno está hecho con Suno. Su plan gratuito no permite uso comercial: antes de vender el juego hay que confirmar el plan de esa cuenta o quitar la pista.
