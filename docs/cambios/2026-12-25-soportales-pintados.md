# Soportales de la plaza con arte pintado y luz de farol

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

Las texturas de los soportales estaban generadas por código y desentonaban. Seba pide arreglarlas y ahora no puede hacer imágenes nuevas, así que se usa arte que ya había.

- Paredes y techo: estuco cosido con retales de la fachada blanca de `andujar/atlas/centro.png`, repetible sin costuras. El techo va más apagado y con humo de velas.
- Pilares, basas y zócalo: la caliza de sillares, con las hiladas a nivel. Antes el fuste era de estuco.
- Los faroles del techo iluminan de verdad pared, pilares y techo, también en la web.
- Se retira `soportal_caliza.png`, que ya no se usa.

## Dónde está

`noche/soportales.gd`, `noche/soportales.gdshader` y `tools/genera_estuco_soportal.py`.

## Cómo comprobarlo

1. Capturas del motor en apaisado, dentro de la galería y desde la plaza.
2. Pendiente: verlo en vertical y en equipos reales.

## Al integrar

El sombreador admite hasta doce faroles.
