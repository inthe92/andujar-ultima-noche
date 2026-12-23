# Escopeta doble de la nueva hoja original HD

## Qué cambia y por qué

Sustituye los ocho recortes procedentes de la miniatura 640×360 por ocho recortes obtenidos de la hoja recién aportada por Sebastián, 2048×1152. El muestreo de la nueva fuente es 84 % y la escala lógica se conserva en 42 %: dos muestras de imagen por punto de la vista. Los PNG pasan de 78–110 px de anchura a 154–209 y de 96–153 px de altura a 188–304. Se conserva el cuerpo y el encuadre de las poses y se recuperan volutas de humo que no estaban completas. Los núcleos luminosos se protegen al quitar el blanco. La pose final vuelve al mismo pivote de reposo en lugar de saltar lateralmente. El almacenamiento teórico RGBA de las ocho texturas es 1,40 MiB (antes 0,36 MiB).

## Dónde está

- `noche/arcade/recursos_propios/armas/doble/`: ocho recortes PNG.
- `noche/arcade/recursos_propios/armas_propias.json`: offsets y densidad 2; mismos estados de animación.
- `tools/importar_doble_hd.py`: extractor de la hoja HD privada e ignorada `recursos_propios/fuentes/arma-doble-hd.jpg`.
- `tools/importar_armas_propias.py`: prioriza el nuevo extractor si la hoja original está presente.

## Cómo comprobarlo

`python3 tools/importar_doble_hd.py` genera una plancha sobre fondo oscuro en `/tmp/arcade-doble-hd-qa.png`. Godot 4.7.2, `--headless --path . --script tools/prueba_arcade_fpp_hd.gd -- --centro --arcade --solo --freedoom --tactil`: cero fallos, incluye la doble y el retorno al pivote. La misma prueba en Compatibility OpenGL sobre Metal abre la escena real con interfaz táctil y captura reposo, destello y recarga horizontal y vertical: cero fallos. Capturas `/tmp/arcade-doble-hd-{horizontal,vertical}-{reposo,destello,recarga}.png`. No se ha jugado en un teléfono físico ni medido FPS sostenidos.

## Al integrar

El grupo doble sigue usando el render genérico de densidad y sus ocho estados anteriores. No se toca simulación, sonido, efectos del mundo o el atlas de armas de suelo. Mantener la hoja fuente privada fuera de Git y exportaciones; no regenerar los sprites desde la miniatura antigua.
