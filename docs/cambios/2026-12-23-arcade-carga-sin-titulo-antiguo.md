# Quitar el título de Mountains en la carga de Arcade

## Qué cambia y por qué
La escena de carga todavía mostraba el nombre del juego anterior antes del aviso irónico. Se deja en negro durante la carga del mapa; el aviso de Arcade es la primera pantalla con texto. Se conserva el aviso de error si no se puede cargar el mapa.

## Dónde está
`noche/portada/inicio.tscn`, `tools/prueba_arcade_audio.gd`. Rama arcade/ultima-resaca.

## Cómo comprobarlo
Abrir Jugar.command de Arcade; no se muestra el nombre anterior y aparece el aviso nuevo. Se verifica el texto vacío del nodo de carga y la escena de Arcade.

## Al integrar
No trasladar a la rama del survival horror. No altera música, plataformas ni partida.
