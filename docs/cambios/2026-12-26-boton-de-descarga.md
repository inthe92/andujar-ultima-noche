# Botón de descarga que reconoce el aparato, y Beta 10

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Las descargas quedaban al fondo de la página y en el móvil no había ningún enlace a la vista.

- Junto a JUGAR hay un botón «Descargar para…» con la versión de quien visita la página y su tamaño: Windows, Linux y Steam Deck, Mac o Android. Se repite al final, y en la lista de descargas la suya sale encendida.
- Al pulsarlo dice en dos líneas cómo abrirlo, porque Windows, macOS y Android avisan la primera vez.
- En iPhone y iPad no hay botón: se explica que se juega en el navegador. En Chromebook y otros sistemas sin versión tampoco sale.
- Un móvil Android en «vista de ordenador» dice que es Linux; se le reconoce porque sólo tiene pantalla táctil.
- Mientras no se publique otra, la de Android avisa: «beta 7, sin los mapas nuevos». Cuando haya una `Andoomjar-Android.apk` en GitHub, el botón la coge sola aunque no sea la última publicación.
- **Beta 10:** las carretas rivales se publicaron con el número de la Beta 9, así que las copias ya instaladas no las veían. Con el número nuevo se actualizan.

## Dónde está

`tools/arcade_web/index.html`, `portada.js` (`APARATOS`, `aparato`) y `portada.css`; `project.godot` para la versión.

## Cómo comprobarlo

Abrir la portada desde cada sistema. Probado en Chromium imitando diez aparatos, en vertical y en horizontal: nada se sale de la pantalla y cada uno recibe su archivo. No se ha probado en aparatos reales.

## Al integrar

Subir `config/version` y `andoomjar/numero` cada vez que se publique.
