# Ilustraciones del lanzacohetes Arcade

## Qué cambia y por qué

Añade el séptimo grupo de arte propio de primera persona, ocho poses extraídas de la lámina 2048×1152 aportada por Sebastián. PNG transparentes de 212×312, densidad 2 respecto a la lona lógica 320×168; se conserva el 80 % de las muestras de la imagen fuente sin ampliar un recorte pequeño. Se han protegido luces pintadas y suavizado exclusivamente los cortes del humo. El encuadre propio amplía un 12 %, oculta los extremos de los antebrazos bajo el HUD y deja libre la retícula; la pose de recarga desciende ligeramente para ocultar el corte de la mano. Son cambios exclusivamente visuales de videojuego.

Incluye también la caja dibujada en la lámina de recompensas: celda 2 del atlas ya existente, sin ampliar dimensiones ni modificar otras celdas. Se conserva el alias CELULAS por compatibilidad y se añade COHETES.

## Dónde está

- `noche/arcade/recursos_propios/armas/lanzacohetes/`: ocho PNG.
- `noche/arcade/recursos_propios/armas_propias.json`: grupo lanzacohetes, estados de animación, offsets y densidad.
- `noche/arcade/vista_brutal.gd`: alias visual 11, encuadre y duración de la animación.
- `noche/arcade/recursos_propios/objetos_romeros.png`: celda 2.
- `tools/importar_lanzacohetes_visual.py`: extractor reproducible, usa las hojas privadas ignoradas `fuentes/arma-lanzacohetes.jpg` y `fuentes/recompensas-nuevas.jpg`.

## Cómo comprobarlo

`python3 tools/importar_lanzacohetes_visual.py` con las dos fuentes originales genera la plancha `/tmp/lanzacohetes-visual-qa.png`. Godot 4.7.2, `--headless --path . --script tools/prueba_arcade_lanzacohetes_arte.gd -- --arcade --freedoom`: cero fallos, ocho texturas importadas, 16 encuadres vertical/horizontal y recorte UV sin bordes visibles de antebrazo. El extractor verifica el atlas, las demás celdas se conservan píxel a píxel. La prueba de partida y captura dentro de la ciudad requiere integrar las mecánicas nuevas, no modificadas aquí.

## Al integrar

El ID11 se resuelve en el alias lanzacohetes propio y los estados de recarga/disparo utilizan exclusivamente las poses de la lámina. No publicar las hojas fuente privadas. El nuevo pickup de arma y el comportamiento en partida se integran separadamente.
