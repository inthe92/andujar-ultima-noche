# Una sola edición para Linux y Steam Deck

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián instaló la versión de Linux y le seguía saliendo la Beta 8. La descarga de la web era correcta. Lo que se abría era la edición aparte de Steam Deck, que se había quedado parada: buscaba actualizaciones del paquete `deck` y la web sólo publicaba `pc`.

- **Las copias antiguas de Steam Deck se actualizan.** `version.json` anuncia también `deck`, con el mismo paquete que `pc`.
- **La edición aparte desaparece.** Quien juega en Steam Deck usa la descarga de Linux, que ya reconoce la consola.
- **El instalador de Steam avisa** si queda en la biblioteca otro Andoomjar que abre una carpeta distinta, y no duplica el acceso si ya existe. No cambia la lista de Steam.
- El LÉEME de Linux explica los botones de atrás, que sólo estaban en el de la edición retirada.

## Dónde está

- `tools/arcade_web/descargas.py`, `tools/arcade_deck/Instalar-en-Steam.sh`, `tools/pc/LEEME-linux.txt`.
- `export_presets.cfg`: sin «Steam Deck Arcade»; los siguientes preajustes bajan un número. Se usan por nombre.
- `noche/actualizar/actualizador.gd` conserva `deck`: lo necesitan las copias ya instaladas.

## Cómo comprobarlo

- Hecho con la copia real de la Beta 8 de Steam Deck contra un servidor local: con el archivo de hoy no pide nada; con el nuevo baja los 402 MB, los comprueba y arranca como Beta 11. En un Linux sin pantalla, no en una consola.
- El instalador, con una biblioteca de Steam simulada: con acceso viejo, con los dos y sin ninguno.
- `tools/prueba_arcade_actualizar.gd` y `tools/prueba_arcade_deck.gd`.

## Al integrar

Surte efecto al publicar. No quitar `deck` de `version.json` mientras pueda quedar alguna copia antigua.
