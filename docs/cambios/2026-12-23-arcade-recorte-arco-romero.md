# Recorte del arco del romero
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita eliminar el fondo rectangular visible sobre el retrato. Se recorta el atlas en el CanvasItem mediante un polígono texturizado que sigue la moldura circular de latón y su emblema superior, dejando ver la escena de juego detrás. El tinte de vida baja se aplica solo al contorno, no a un rectángulo. No se altera el archivo de referencia ni se añade ninguna textura.

## Dónde está
`noche/arcade/hud_romero.gd`.

## Cómo comprobarlo
Abrir Arcade con Jugar.command. El arco sobresale limpiamente sobre el marco inferior. Captura visual Metal en la escena Ollerías.

## Al integrar
Solo Arcade, sin modificación del juego ni de las armas. No añade postprocesado.
