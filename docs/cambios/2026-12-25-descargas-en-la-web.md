# Descargas de Windows, Linux y Mac en la web

**Fecha:** 25-12-2026 · **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

La web ofrece las versiones de Windows, Linux y Mac sin depender de una publicación de GitHub. Se montan solas cada vez que se publica la web, así que siempre llevan la misma versión que se juega en el navegador.

Cloudflare Pages no admite archivos de más de 25 MiB. Cada ZIP se guarda en trozos y un programa pequeño los une al bajarlo. Los tres sistemas comparten el mismo juego, que se guarda una vez.

La actualización automática mira ahora en la web (`/descargas/version.json`) y baja esos mismos trozos. Steam Deck y Android se siguen enseñando desde GitHub cuando haya una publicación; por ahora no tienen paquete de actualización en la web.

## Dónde está

- `tools/arcade_web/descargas.py`: parte los ZIP y escribe el índice y la ficha de actualización.
- `tools/arcade_web/descargas.js`: los une al vuelo. Se publica como `_worker.js` y sólo atiende `/descargas/Andoomjar-*`.
- `tools/arcade_web/portada.js`: sección de descargas.
- `.github/workflows/arcade-cloudflare-pages.yml`: monta los tres sistemas y arranca el de Linux antes de publicar.
- `noche/actualizar/actualizador.gd`: baja por trozos desde la web.
- Rama `texturas-hd`: las texturas grandes de escritorio, fijadas por commit en el flujo. Si se rehacen con `tools/pc/texturas_hd.py`, hay que subirlas ahí y cambiar `TEXTURAS_HD`.
- Se retira `tools/pc/publicacion.py`, que preparaba la publicación de GitHub.

## Cómo comprobarlo

- `prueba_arcade_actualizar.gd`.
- `npx wrangler pages dev` sobre una carpeta hecha con `descargas.py`: los tres ZIP salen idénticos y una descarga cortada continúa.

## Al integrar

Para sacar una versión nueva: subir `numero` y `config/version` en `project.godot` y publicar la web. Los juegos instalados comparan ese número.
