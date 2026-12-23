# Sin niveles ni experiencia

## Qué cambia y por qué
El combate es continuo: se eliminan el contador de XP, las cartas, los niveles, las pausas de selección y los poderes automáticos por rangos. Se conservan las armas, la puntuación y las rachas, los potenciadores físicos temporales y las explosiones del propio juego.

## Dónde está
`noche/arcade/resaca.gd`, `noche/arcade/director.gd`, `noche/partida.gd`, `noche/arena.gd`, HUD y controles táctiles.

## Cómo comprobarlo
Bajas y oleadas no interrumpen la simulación. La prueba `tools/prueba_arcade_resaca.gd` comprueba explosiones, recompensas y jefe de la quinta oleada sin XP.

## Al integrar
Las armas se encuentran en los pickups de la ciudad y no se desbloquean por nivel; no cambiar el modo Historia.
