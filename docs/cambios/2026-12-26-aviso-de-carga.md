# La carga avisa de que la primera vez tarda

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Al estrenar la versión de Mac, Sebastián vio la carga parada más de un minuto y dudó de si funcionaba. El juego estaba compilando los efectos para su gráfica, con la barra quieta. En PC, Mac y móvil, en ese tramo el consejo se cambia por «La primera vez puede tardar un par de minutos. No lo cierres». En la web no sale.

## Dónde está

- `noche/arcade/pantalla_carga.gd`: `PACIENCIA`.
- `noche/idioma/ingles.gd`: su inglés.

## Cómo comprobarlo

- Suites `arcade_carga`, `arcade_menu` y `arcade_idioma`: bien. Falta verlo en pantalla en un Mac.

## Al integrar

- No acorta la espera. El sistema guarda lo compilado, así que las siguientes cargas deberían ser más cortas; falta medirlo.
