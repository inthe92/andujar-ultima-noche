# Beta 9 y una sola descarga para Linux y Steam Deck

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

- **Beta 9:** sube el número de versión. Sin eso, las copias ya instaladas en Windows, Linux y Mac no verían que hay novedades.
- **Linux y Steam Deck, juntos:** eran el mismo juego en dos paquetes. La descarga de Linux lleva ahora `Instalar-en-Steam.sh` y su icono, y reconoce la consola sola. La web deja de ofrecer la edición aparte.
- **Dificultad:** no se toca, por decisión de Sebastián. Se estudiará más adelante.

## Dónde está

- `project.godot`: versión y número.
- `tools/pc/empaquetar.py` y `tools/arcade_deck/Instalar-en-Steam.sh`: el instalador va en el paquete de Linux y vale para los dos nombres del programa.
- `tools/pc/LEEME-*.txt`, `tools/arcade_web/index.html` y `tools/arcade_web/portada.js`.

## Cómo comprobarlo

- Descomprimir `Andoomjar-Linux.zip`, ejecutar `Instalar-en-Steam.sh` y abrir el juego desde Steam.

## Al integrar

- La edición antigua de Steam Deck busca sus actualizaciones en otro paquete y no pasa sola a la Beta 9: hay que bajar la de Linux una vez. Las partidas se conservan, están en la misma carpeta.
- El instalador nuevo se ha probado en Linux, no en una Deck real.
