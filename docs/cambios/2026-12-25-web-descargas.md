# Web: descargas y vídeo de juego nuevo

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

- Sección «Juégalo sin navegador» con Windows, Steam Deck, Linux, Mac y Android. Se llena sola con lo que haya en la última publicación de GitHub que no sea preliminar; si no hay ninguna, no aparece y sigue el enlace a la beta 7 de Android.
- El vídeo de juego se ha vuelto a grabar: ya salen los proyectiles nuevos y las calles limpias.

## Dónde está

`tools/arcade_web/index.html`, `portada.css`, `portada.js` y `medios/partida.*`.

## Cómo comprobarlo

1. Chromium en 1280×800 y 390×844, con publicación, sin ella y con los nombres de archivo de verdad.
2. Exportación web completa, `prueba_navegador.cjs`, `prueba_carga.mjs` y `prueba_gyro.mjs`.

## Al integrar

Los nombres de los archivos de la publicación no pueden cambiar: `Andoomjar-Windows.zip`, `-SteamDeck.zip`, `-Linux.zip`, `-macOS.zip` y `Andoomjar-Android.apk`. El navegador de quien visita la página consulta `api.github.com`.
