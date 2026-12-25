# Repartir una oleada sin repetir el cálculo del barrio por enemigo

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (9da88bd)

## Qué cambia y por qué

Los picos de CPU de la horda coincidían con la aparición de grupos de cuatro o cinco demonios en el mismo tic: cada uno volvía a comprobar colisiones de todos los nodos cercanos y lanzaba hasta 32 rayos. Ahora cada nodo recuerda si está despejado para un radio mientras dura la vecindad, y la búsqueda se detiene cuando ningún candidato restante puede ganar. Los puntos elegidos y el consumo de azar son idénticos. No cambian dificultad, distancias ni cantidad de enemigos.

## Dónde está

`noche/arcade/director.gd` (`seleccionar_cercano`), la prueba nueva `tools/prueba_arcade_seleccion_rapida.gd` y su registro en `tools/equipo.py`.

## Cómo comprobarlo

1. Ejecuta `godot --headless --script res://tools/prueba_arcade_seleccion_rapida.gd -- --centro --arcade --solo`. Compara con la búsqueda completa en 40 lugares y 200 apariciones: 200 iguales.
2. Mismo recorrido de 1.500 tics en la oleada 10, en Linux: los ocho picos de aparición pasan de 4,6–6,9 ms a 2,2–3,5 ms en el director. La mediana del tic no cambia (0,83 ms). Falta medir en móvil y Deck.

## Al integrar

La memoria vive en `vecinos_aparicion` y se vacía al cambiar de nodo o de mapa. Si en el futuro una calle se bloquea durante la partida, llama a `refrescar_puntos`.
