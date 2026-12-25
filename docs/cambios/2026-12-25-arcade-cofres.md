# Cofres que se rompen: vida y munición para retirarse

## Qué cambia y por qué
Catorce cofres pegados a las fachadas, cuatro alrededor de la plaza de salida, y dos en San Miguel. Dan un motivo para retirarse cuando se va justo.

- Se abren de **un tiro, una patada o una explosión**. El tiro no se gasta en el cofre: sigue hacia lo que haya detrás. Un enemigo delante lo tapa.
- Sueltan **lo que falte en ese momento**: 30 de vida, munición doble del arma más escasa, o las dos cosas. Si no falta nada, un premio menor.
- Se reponen a los 55 segundos, nunca delante del jugador.
- Con **35 de vida o menos**, la guía de pantalla lleva a lo más cercano que cure.

## Dónde está
`noche/arcade/cofres.gd`. El dibujo es el baúl de la lámina de objetos que ya estaba en el juego: no añade texturas.

## Cómo comprobarlo
`tools/prueba_arcade_cofres.gd`.

## Al integrar
Un solo lote de dibujo. Los cofres no se guardan: al continuar una partida están llenos.
