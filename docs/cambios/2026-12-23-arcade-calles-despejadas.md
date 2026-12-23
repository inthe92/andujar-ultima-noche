# Calles despejadas y cenizas temporales

## Qué cambia y por qué
El Arcade precisa lectura clara de enemigos, recompensas y rutas. Se retiran vallas decorativas, bolardos, conos, sangre ambiental, basura suelta y mobiliario de terrazas repetido. Las cenizas aparecen tras la secuencia completa de muerte, duran 2,2 segundos y se limita su número a ocho.

## Dónde está
`noche/arcade/limpieza.gd`, `noche/arena.gd`, `noche/arcade/demonios.gd`.

## Cómo comprobarlo
`tools/prueba_arcade_muertes.gd`, `tools/prueba_arcade_tactil.gd`, `tools/prueba_impulsos_arcade.gd`; comprobar paso libre y progresión de créditos.

## Al integrar
La limpieza sólo se aplica al arrancar Arcade antes del índice de colisiones. La escena editable conserva todos los objetos y la rama Historia no cambia. Conserva coches, fuentes, farolas, árboles, bancos, contenedores, verja arquitectónica y accesos comprables.
