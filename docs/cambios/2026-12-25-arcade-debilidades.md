# Debilidades a la vista y ronda invitada de verdad

## Qué cambia y por qué

**Debilidades.** Cada demonio sufre más con ciertas armas, y muchos también si les das mientras atacan, pero el juego no lo decía. Ahora la marca de acierto lo cuenta:

| Marca | Significado | Tono |
| --- | --- | --- |
| Dorada, gruesa y larga | Arma buena, o le has pillado atacando | Más agudo |
| Gris y corta | Resiste: apenas le haces daño | Más grave |
| Blanca | Daño normal; más larga si es crítico | Normal |
| Roja | Baja | Como antes |

El largo y el grosor también cambian, para no depender del color. El dorado era antes del crítico, que pasa a blanco largo.

La primera vez que disparas a un demonio con un arma que no es la buena sale un consejo: «HERRERO DEL YUNQUE · MEJOR CON MOTOSIERRA O CUANDO ATACA». Nombra un arma que llevas y con munición; si no tienes ninguna, dice cuál buscar. Sale una vez por demonio mientras el juego siga abierto. La Borracha y la Virgen no tienen debilidad.

**No cambia ningún daño.** Marca y consejo se deducen de `resaca.multiplicador`.

**Ronda invitada.** El cartel salía cada siete bajas y no daba nada. Ahora sale cada siete bajas **seguidas** y suelta una caja de munición segura, doble si esa baja ya la daba. Si no te hace falta munición: un petardo, 10 de vida o 300 puntos, por ese orden. La caja no cuenta para el petardo de cada cuatro cajas.

**Explosiones.** Si una explosión mata a uno y roza a otro, la marca es de baja; antes podía salir la normal.

## Dónde está

- `noche/arcade/debilidades.gd`: medida y consejo.
- `noche/arcade/feedback.gd`: color, largo y tono de la marca.
- `noche/arcade/director.gd` (`RONDA_CADA`, `convidar`) y `noche/arcade/botin_municion.gd`.

## Cómo comprobarlo

1. Suite `arcade_debilidades`: compara marca y daño en 8 armas por 16 demonios, atacando y sin atacar.
2. En pantalla: dispara la pistola a un Cofrade quieto y luego mientras ataca.
3. Pendiente: que alguien juegue varias oleadas para ver si la munición extra sobra.

## Al integrar

Para cambiar una debilidad basta con tocar `resaca.multiplicador`.
