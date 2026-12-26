# Ajustes de vídeo completos en ordenador

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

En la edición de Windows había jugadores que no encontraban ajustes de vídeo. Las opciones de imagen sólo existían con Vulkan y sin pantalla táctil: si el juego arrancaba en OpenGL, o el portátil era táctil, desaparecían todas, incluida la pantalla completa.

- **Menú VÍDEO** dentro de Ajustes, en todos los ordenadores: pantalla, tamaño de ventana, nitidez, efectos, escalado, límite de FPS y sincronización vertical.
- Sin Vulkan, efectos y escalado se quedan apagados y dicen por qué. El resto funciona.
- **Portátiles táctiles:** ya no se confunden con un móvil. Los botones salen si se toca la pantalla y se quitan al pulsar una tecla.
- Se guarda con el resto de ajustes, en `imagen`.

## Dónde está

- `noche/arcade/perfil_deck.gd`: nitidez, límite, sincronización y ventana. Las consolas y la web no cambian.
- `noche/arcade/menu_principal.gd` y `noche/arcade/hud.gd`: la vista `video`.
- `noche/arena.gd` y `noche/noche.gd`: cuándo se crea el perfil y cuándo se considera táctil.

## Cómo comprobarlo

- `tools/prueba_arcade_video.gd` (en `tools/equipo.py`) recorre el menú con Vulkan y con OpenGL.
- A mano: Ajustes, Vídeo. F11 cambia a pantalla completa.

## Al integrar

No se ha probado en un Windows real.
