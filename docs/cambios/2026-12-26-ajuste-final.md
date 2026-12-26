# Ajuste final de las mejoras

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`, encima de [las sesenta mejoras](2026-12-26-las-sesenta.md)

Medido con `tools/simular_arcade.gd`, habilidad 0,6 y la Taberna a medias salvo donde se dice. Entre 9 y 12 partidas por caso: una o dos victorias arriba o abajo pueden ser suerte.

## Partidas ganadas

| Plaza | Gana |
|---|---|
| Procesión de ánimas | 9 de 12 |
| Quemaolivos | 7 de 9 |
| Santa Compaña, Campanero | 7 de 12 cada una |
| Avaro | 4 de 6 |
| Sangre hirviendo | 5 de 9 |
| Juntar una familia | 6 de 12 |
| Explosiones | 4 de 9 |
| Rebotes y fuego, Al borde | 5 de 12 cada una |
| Al azar, Plomo, Campanas | 4 de 12 cada una |
| Últimas balas | 2 de 12 |
| Espejo, Últimas balas con sangre | 1 de 12 cada una |

Las de Procesión, Santa Compaña, familia, azar, Plomo, Campanas y Avaro son de antes del último retoque. «Quema» (fuego sin aceite) ganó 1 de 12 antes del retoque y después no terminó de medirse.

| Otros | Al azar | Con una familia |
|---|---|---|
| Puente (9 partidas) | 1 | 5 |
| Santuario (9 partidas) | 3 | 3 |

Plaza con una familia: con la Taberna vacía, 1 de 9; llena, 6 de 9. Los precios no cambian. La Subida no se mide hasta que tenga sus veinte oleadas.

## Qué cambia

- **Fuego:** quema alrededor de un 30 % más.
- **Pólvora:** suben las balas explosivas, la mecha corta y la metralla.
- **Plomo pesado y Bala de sangre:** pegan más, y la sangre cuesta mucha menos vida.
- **Sangre hirviendo:** la herida revienta con más fuerza y más lejos.
- **Taladro:** si no hay nadie detrás, pega más. Antes no servía contra un jefe.
- **Ánimas:** encogen cerca de la cámara para no tapar la pantalla.
- **Jugador automático:** usa la red de caminos a pie, se aparta de la orilla de lava y va a por el último demonio.

## Pendiente

- Probarlo con personas y en un móvil. El robot no se asusta ni mira a otro lado.
- El robot se atasca de vez en cuando con el último demonio a unos 17 m; esas partidas cuentan como perdidas.
