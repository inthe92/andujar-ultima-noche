# La versión de Mac se baja como imagen de disco

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián pidió lo habitual en Mac: una imagen que se abre y enseña el juego junto a Aplicaciones, para arrastrarlo. `Andoomjar-macOS.dmg` sustituye al ZIP; el enlace antiguo lleva al nuevo. La ventana lleva el Santuario y la lava de la lámina de Steam, con las instrucciones en los dos idiomas.

El archivo del juego va seguido y sin comprimir dentro de la imagen, así que la web lo sigue compartiendo con Windows y Linux y no crece.

## Dónde está

- `tools/pc/imagen_mac.py`: monta la imagen en Linux con `xorriso`.
- `tools/pc/ventana_mac.py`: rehace el fondo y la colocación (`tools/pc/mac/`). Sólo hace falta al cambiar el dibujo.
- `tools/arcade_web/descargas.py` y `descargas.js`: la parten y la sirven.
- `.github/workflows/arcade-cloudflare-pages.yml`: instala `xorriso`.
- `portada.js`, `index.html`, `idiomas.js` y `LEEME-macos.txt`: nuevas instrucciones.

## Cómo comprobarlo

- En macOS 27, con una imagen mínima: `hdiutil verify` la da por válida y su contenido monta con el acceso a Aplicaciones.
- `node --test tools/arcade_web/prueba_descargas.mjs`: las sumas cuadran, los tres sistemas comparten el juego, el enlace antiguo lleva al nuevo y no se monta nada con tildes. Necesita `xorriso`.

## Al integrar

- **Pendiente en un Mac:** ver la ventana con su fondo y abrir el juego desde la imagen completa.
- La imagen no quita el aviso de Apple la primera vez; para eso hace falta una cuenta de desarrollador, que es de pago.
