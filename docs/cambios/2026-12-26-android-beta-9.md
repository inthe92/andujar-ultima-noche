# Android: beta 9 lista para firmar

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

La descarga de Android de la web seguía siendo la beta 7, del 24 de diciembre: sin mapas nuevos. Los paquetes de PC se generan al publicar; el de Android no, porque va firmado con una clave que sólo está en el Mac de Sebastián.

- `versionCode` 4 y versión `0.2-beta.9`, con el mismo identificador. Se instala encima de la beta 7 si se firma con la misma clave.
- `tools/android/firmar.sh` firma, comprueba que la huella es la de siempre y pregunta si se publica en GitHub. La contraseña sale del Llavero; no se enseña ni se guarda.
- La portada ya busca `Andoomjar-Android.apk` en la última publicación de GitHub: al subirla, el botón cambia solo, sin volver a publicar la web.

## Dónde está

`export_presets.cfg` («Android Arcade») y `tools/android/firmar.sh`.

## Cómo comprobarlo

1. Exportar «Android Arcade» sin firmar.
2. Junto al paquete: `firmar.sh`, `apksigner.jar` y `apksig.jar` (Android build-tools), `version.txt` y `suma.txt` (SHA-256).
3. `bash firmar.sh` en el Mac.

Comprobado: identidad y permisos del paquete, arranque del juego con lo que lleva dentro (en un PC, con controles táctiles) y el script de firma con una clave de ensayo. Pendiente: un teléfono real.

## Al integrar

Subir `version/code` en cada versión nueva. Nunca guardar la clave ni la contraseña en el repositorio.
