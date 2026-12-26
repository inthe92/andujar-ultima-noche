# La publicación espera a que el juego termine de cargar

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Antes de publicar se arranca la versión de Linux y se para todo si falta algún recurso. Se cerraba a los 300 fotogramas, a media carga, y el motor daba por perdidos recursos que sí estaban. Con el juego de ahora salían 74 errores falsos, suficientes para parar la publicación. Ahora espera 4.000 fotogramas.

## Dónde está

- `.github/workflows/arcade-cloudflare-pages.yml`, en «Montar las versiones de Windows, Linux y Mac».

## Cómo comprobarlo

- El mismo juego exportado: 74 errores a los 300 fotogramas; a los 4.000, ninguno de recursos ni de programa, en Linux y en un Mac. Quedan tres avisos de memoria al cerrar, que la comprobación no mira.
- La aplicación de Mac exportada con Godot pasa `codesign --verify --deep --strict`.

## Al integrar

- Sin cambios en el juego. Falta verlo en una publicación de verdad.
