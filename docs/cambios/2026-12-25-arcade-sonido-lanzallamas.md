# El lanzallamas suena y no da tirones

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Con el chorro activo, `arena.gd` pedía el sonido `siseo`, que Arcade no cargaba. Cada 0,24 s saltaba un error: no se oía nada y ese fotograma se quedaba a medias, sin actualizar la vista. Las pruebas no lo veían porque corren en silencio. Apareció al grabar el tráiler con sonido.

## Dónde está

`noche/noche.gd`, `_ready()`: Arcade carga `noche/siseo.wav`, que ya iba en la versión web.

## Cómo comprobarlo

1. Coge el lanzallamas y mantén el disparo: debe oírse el soplido.
2. `tools/prueba_arcade_lanzallamas.gd` lanza un fotograma sin silenciar y comprueba que el sonido sale. Pendiente: oírlo en un móvil real.
3. Pasan las 90 suites en Linux, sin pantalla.

## Al integrar

Sin cambios de guardados, controles ni dependencias.
