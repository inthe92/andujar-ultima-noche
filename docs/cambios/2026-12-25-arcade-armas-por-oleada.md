# Cada arma se gana superando una oleada

## Qué cambia y por qué

Petición de Seba: que cada arma pida superar cierta oleada. Antes las siete estaban abiertas desde el principio y bastaba con saberse el mapa. Siguen en las mismas calles, pero selladas:

| Al superar la oleada | Arma | Por qué ahí |
|---|---|---|
| — | Pistola | Se empieza con ella |
| 1 | Escopeta | Castiga al Romero, el primer demonio |
| 2 | Fusil | En la 3 llega la Paloma |
| 3 | Motosierra | En la 4 llega el Cofrade |
| 5 | Escopeta doble | Premio del primer jefe grande |
| 6 | Desbrozadora | En la 7 llega el Cofrade de la Maza |
| 8 | Ballesta | En la 9 llega la Incensaria Alada |
| 9 | Lanzacohetes | En la 10 espera el Portador del Trono |

- Un arma sellada se ve apagada, sin círculo rojo ni columna. Al acercarse, un cartel dice qué oleada hay que superar.
- Al superar la oleada, el aviso dice qué arma se abre y en qué calle está. Hay que ir a por ella.
- La rueda de armas muestra la oleada que falta.
- El consejo de debilidades no manda a buscar un arma sellada.
- Un guardado anterior conserva las armas que ya tenía. No cambia el formato del guardado.

## Dónde está

- `noche/arcade/pickups.gd`: `REQUISITO` es la única tabla; `sellada`, `liberadas` y `cartel`.
- `director.gd` (aviso), `hud.gd` (cartel), `rueda_deck.gd`, `debilidades.gd`, `recursos_propios/atlas_sprite.*` (arma apagada).

## Cómo comprobarlo

1. Suite `arcade_sellos`: orden de apertura, cartel, aviso, señales y guardado antiguo.
2. `arcade_olas` gana la primera oleada sólo con la pistola, con un tirador automático que no recibe daño. No mide la dificultad para una persona.
3. Pendiente: jugar las diez primeras oleadas y decir si la 1 con pistola se hace larga.

## Al integrar

Para mover un arma, cambia su número en `REQUISITO`. Las pruebas que recogen armas del mapa ponen antes `superadas=9`. Se cambió en `desbrozadora`, `lanzacohetes`, `berserk_ballesta`, `arsenal` y `pickups`.
