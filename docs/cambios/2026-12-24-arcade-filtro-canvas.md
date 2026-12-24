# Filtro de borde del arma compatible con compilador de Godot

## Qué cambia y por qué
Godot 4.7.2 reportaba errores al pasar el sampler integrado TEXTURE del lienzo a una función. Ahora se consulta directamente en fragment(), conservando los mismos cálculos y descartes de píxeles transparentes; el shader espacial usa el mismo filtro.

## Dónde está
`noche/arcade/borde_canvas.gdshader` y `borde_sprite.gdshaderinc`.

## Cómo comprobarlo
`tools/prueba_arcade_bordes.gd` con el mapa Arcade: 0 fallos, log sin errores del compilador, sin cambiar texturas.

## Al integrar
Sin nuevas dependencias, sin cambio de resolución ni de efectos; revisar una captura real de la vista del arma.
