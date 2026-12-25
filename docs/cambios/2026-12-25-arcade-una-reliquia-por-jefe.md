# Una reliquia por jefe y diez segundos de descanso

## Qué cambia y por qué
Al pasar la primera oleada podían caer varias tandas de reliquias seguidas: una por el jefe y otra por cada nivel ganado. Cortaba el ritmo.

- **Una tanda por jefe**; dos en los grandes (oleadas 5, 10, 15 y 20).
- **Los niveles no se pierden:** cada nivel ganado hace que la siguiente reliquia valga por uno más (`DEDO SUELTO ×3`). Lo que no cabe en esa reliquia pasa a otra que ya tengas. Los pactos no se multiplican.
- **Cuenta atrás de 10 segundos** (`OLEADA 2 EN 7`) entre jefe y oleada, sin parar el juego: se puede recoger, elegir y recargar. La racha espera durante la cuenta.

Sustituye a la regla «otra por cada nivel» de la nota de reliquias y Taberna.

## Dónde está
`noche/arcade/bendiciones.gd` (`empuje`, `saltos`, `repartir`), `reliquias.gd`, `director.gd` (`REPOSO_OLA`, `cuenta_atras`), `hud.gd` y `checkpoint.gd`.

## Cómo comprobarlo
`prueba_arcade_reliquias.gd`, `prueba_arcade_ritmo.gd` y `prueba_arcade_checkpoint.gd`.

## Al integrar
La partida ideal dura unos dos minutos más por los descansos. Los guardados anteriores siguen valiendo.
