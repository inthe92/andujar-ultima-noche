# Portada nueva de la web

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

La web era una pantalla con el logo, dos botones y un bloque de letra pequeña. Ahora presenta el juego con su propio arte:

- Portada con la cinemática de la plaza de fondo y el botón Jugar sobre el pentagrama. La cinemática completa (30 s, con sonido) se abre aparte.
- Vídeo grabado dentro del juego. Lo maneja un piloto automático en situaciones preparadas; no es una partida entera.
- Archivo de leyendas: ocho jefes que se giran arrastrando y atacan, con los textos del juego. La Falsa Virgen sale en silueta.
- Balas, arsenal, controles por dispositivo, descarga de Android, modo 720p y créditos.
- Pantalla de carga con barra y consejos.

Al pulsar Jugar se desmonta la portada entera, vídeos incluidos, para no quitarle memoria al juego. Cada vídeo se descarga sólo cuando está a la vista, y no se mueve si el sistema pide menos movimiento o ahorro de datos.

## Dónde está

- `tools/arcade_web/index.html`, `portada.css`, `portada.js`. La carga del juego sigue en `arranque.js`, sin cambios.
- `tools/arcade_web/medios/` · imágenes, tipografía y vídeos. Las imágenes salen del arte del juego con `preparar_medios.py`; los vídeos se comprimieron con ffmpeg (H.264, CRF 25-27) desde los originales, que quedan en local.
- `exportar.py` copia los medios y `verificar.py` comprueba que no falte ninguno.

## Cómo comprobarlo

1. Exporta y abre `sitio/dist` con un servidor local.
2. Probado en Chromium a 1366×768, 390×844 y 844×390; `prueba_navegador.cjs` entra al juego desde el botón nuevo; `prueba_carga.mjs` y `prueba_gyro.mjs` pasan. Safari y teléfonos reales, pendientes.

## Al integrar

La web pesa unos 20 MB más en disco, pero no se descargan de golpe. La imagen para compartir es `medios/cartel.jpg`.
