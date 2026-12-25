# Recargar es un movimiento seguido

## Qué cambia y por qué

Fusil, doble, escopeta, ballesta y lanzacohetes tienen entre una y tres poses de recarga y pasaban de una a otra en seco. Siguen faltando 16 dibujos (`docs/arcade-sprites-pendientes.md`); mientras llegan, se anima lo que hay:

- El arma baja e inclina con la pose de reposo, cambia de dibujo en el punto más hundido, trabaja y sube ya cargada. El giro acerca las inclinaciones de los dos dibujos justo en el cambio.
- Cada paso de la recarga tiene su propio gesto: cada cartucho de la escopeta, el cargador, la manivela de la ballesta.
- Tras girar, el arma baja lo necesario para que no se vea dónde se cortan los antebrazos.

**Las manos ya no quedan detrás de los paneles.** El arma se apartaba tanto al recargar que en horizontal el panel tapaba el cohete y la calavera. Ahora se aparta menos, sin tapar la mira. En móvil vertical el arma se apoya a media altura del pie, y se ven cargador y cartuchos.

No cambian la duración de la recarga, la munición ni ningún PNG. La pistola no lleva gesto: ya tiene quince poses.

## Dónde está

- `noche/arcade/vista_brutal.gd`: `pose_recarga`, `cortes`, `gesto_recarga`, `mover_esquinas`, `LADO_RECARGA`.
- `noche/arcade/hud.gd`: apoyo del arma en vertical.

## Cómo comprobarlo

1. Suite `arcade_recarga_gesto`: empieza y acaba en su sitio, ningún avance supera el 7,5 % de pantalla por imagen, el dibujo cambia abajo y no asoma el corte del brazo.
2. `arcade_fpp_borde` y `arcade_hud_armas` pedían 40 puntos de desplazamiento lateral a todas las armas. Para doble y ballesta piden ahora 5, porque los 40 eran los que metían la mano tras el panel.
3. Pendiente: verlo en un móvil y una Deck reales.

## Al integrar

Al añadir poses a `reload` en `armas_propias.json` se reparten solas en el tiempo de trabajo. Con cinco o más, baja `GESTO_PASO_BAJA`.
