# La web y la publicación, listas para un repositorio privado

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián quiere el repositorio privado. Tal como estaba, al cambiarlo habrían dejado de funcionar la publicación y la descarga de Android.

- **Texturas grandes:** la publicación las baja identificándose con el permiso de lectura del propio trabajo. La credencial va por el entorno, no en la orden ni en un archivo.
- **Android:** la web ya no pregunta a GitHub ni enlaza sus publicaciones. Al publicar se baja el paquete firmado, se comprueba su huella y se sirve a trozos desde la web, como los de ordenador. Mientras no haya otro sigue siendo la beta 7, con su aviso.
- **Consecuencia:** subir una versión de Android a GitHub ya no cambia la web por sí solo. Sale en la siguiente publicación, y `firmar.sh` lo dice.
- **Enlaces al código:** fuera del pie de la web y de los créditos.
- **Pantallas de 320 px en inglés:** la lista de armas ya no se sale 2 px.

## Dónde está

`.github/workflows/arcade-cloudflare-pages.yml`, `tools/arcade_web/android.py`, `descargas.py`, `descargas.js`, `portada.js`, `portada.css`, `index.html`, `tools/android/firmar.sh` y `docs/creditos.md`.

## Cómo comprobarlo

```sh
node --test tools/arcade_web/prueba_descargas.mjs
```

No necesita el juego exportado. Une los cuatro paquetes, sigue una descarga cortada, rechaza un APK incompleto y comprueba que la página no dependa del repositorio. La portada se ha visto en Chromium a tamaño de ordenador, a 375 px y a 320 px. La identificación contra GitHub se prueba de verdad en la primera publicación: hacerla **antes** de cambiar la visibilidad.

## Al integrar

1. Publicar y comprobar que el botón de Android baja el APK entero desde la web.
2. Sólo entonces cambiar la visibilidad en GitHub.

Al pasar a privado con el plan gratuito, GitHub apaga la web antigua de `inthe92.github.io/andujar-ultima-noche`, borra las estrellas y no toca las copias públicas que ya haya hecho otra gente. Las publicaciones gastan unos diez de los cerca de 2.000 minutos mensuales.
