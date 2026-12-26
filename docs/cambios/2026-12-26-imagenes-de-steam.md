# Imágenes para el modo Juego de Steam

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

En la Steam Deck el juego salía con un hueco gris: el instalador sólo ponía el icono. Ahora coloca también portada, imagen ancha, fondo y logotipo.

- Busca Andoomjar en la lista de juegos ajenos de Steam y copia las imágenes con su número. Sólo lee esa lista, no la escribe.
- El logotipo se coloca arriba en el centro, sobre el cielo, para no tapar la carreta.
- No pisa imágenes puestas a mano. `--quitar` borra sólo las nuestras.
- Salen de las láminas de Sebastián y del logotipo. Ver `2026-12-26-laminas-de-carga.md`.

## Dónde está

- `tools/arcade_deck/Instalar-en-Steam.sh` y `tools/arcade_deck/steam/`.
- `tools/arcade_deck/montar_imagenes.py`: las monta con `lamina-portada`, `lamina-ancha` y `lamina-heroe`, que se dejan en esa carpeta y no se suben.
- `tools/pc/empaquetar.py` y `tools/arcade_deck/empaquetar.sh`: las meten en el paquete.

## Cómo comprobarlo

- Probado con una carpeta de Steam simulada: poner, no pisar, repetir y quitar.
- **Falta probarlo en una Steam Deck real.**

## Al integrar

- Hace falta un paquete de Linux nuevo para que llegue a los jugadores.
