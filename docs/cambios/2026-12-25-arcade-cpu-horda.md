# La horda llena cuesta menos CPU y se comporta igual

## Qué cambia y por qué

Con 36 demonios vivos, el juego repetía muchas cuentas que daban siempre lo mismo. Ahora:

- Choque y visión contra el mapa prueban cada coche o árbol una sola vez por celda y usan tipos fijos.
- La altura del suelo mira solo las calzadas de su celda de 4 m, no todas.
- La separación entre demonios compara a cada uno con los que tiene cerca, no con toda la horda.
- Los proyectiles descartan antes a los demonios que quedan lejos.
- Cada pose de un sprite se resuelve una vez y el sprite solo se rehace al cambiar de pose.
- El HUD recuerda el tamaño de sus rótulos y busca el nombre de la calle cada medio metro.

Mediana por fotograma con la horda llena, en Linux sin pantalla y media de dos pasadas:

| Ola | Simulación | Dibujo de la horda |
|---|---|---|
| 10 | 2,08 → 1,84 ms | 1,49 → 1,20 ms |
| 16 | 2,56 → 2,09 ms | 1,70 → 1,25 ms |
| 20 | 2,00 → 1,88 ms | 1,65 → 1,26 ms |

No son FPS ni se han medido en móvil o Steam Deck.

Corrige un error de paso: algunos puntos a unos 70 m de la calle Valenciana contaban como calzada y un demonio subía 4 cm durante un instante.

## Dónde está

`noche/centro.gd` (`blocked`, `visible`), `noche/aceras.gd` (`calzadas_en`, `altura`), `noche/partida.gd` (`preparar_vecinos`, `move_enemy`, `step_bolts`), `noche/arcade/demonios.gd` (`ficha`, `dibujar`), `noche/arcade/hud.gd` (`barrio`) y `noche/arcade/hud_comic.gd` (`encajar`).

## Cómo comprobarlo

1. `godot --headless --path . --script res://tools/prueba_arcade_horda_equivalente.gd -- --centro --arcade --solo` compara cada consulta con su versión directa: 4.000 choques, 3.000 rayos, 6.000 alturas, las parejas de una horda apretada, 900 poses y 700 rótulos. Debe terminar en `0 fallos`.
2. Está registrada en `python3 tools/equipo.py`, con el resto de suites Arcade.
3. Jugando las olas 10, 16 y 20 en paralelo con la versión anterior, el estado visual coincide fotograma a fotograma, descontando los 4 cm corregidos.

## Al integrar

- Las fichas de pose se comparten: quien las lea no debe editarlas.
- Si cambian las calzadas tras `preparar`, hay que vaciar `carriles_celda`.
- Un tipo de obstáculo nuevo en `cells` debe añadirse también a la versión directa de la prueba.
