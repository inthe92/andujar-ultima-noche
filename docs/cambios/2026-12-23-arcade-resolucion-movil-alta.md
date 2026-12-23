# Resolución móvil alta por defecto

## Qué cambia y por qué
El usuario prefiere imagen nítida en un móvil potente. Se pasa de un máximo de 480×960 a 1080×2340 píxeles de lienzo, limitado por la densidad física y conservando la relación de aspecto. No se cambia el tamaño CSS ni la escala lógica del HUD.

## Dónde está
`tools/arcade_web/arranque.js`, `tools/arcade_web/prueba_carga.mjs`.

## Cómo comprobarlo
Pruebas Node de carga: un viewport simulado de 852×393 con densidad 3 y zona segura de 762×393 obtiene 2094×1080; sin margen 2340×1079. Girar conserva proporciones y controles. No se ha medido el rendimiento físico del iPhone.

## Al integrar
Solo cambia el lienzo táctil web; el escritorio y los efectos del juego permanecen intactos.
