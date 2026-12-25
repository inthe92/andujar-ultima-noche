# Interfaz Arcade con un solo estilo

## Qué cambia y por qué

La interfaz mezclaba dos tipografías, tenía rótulos encima de los marcos, avisos que se pisaban y menús de fondo morado ajeno a la paleta. Se rehace con el arte de metal negro que ya existía.

- **Marcos nítidos.** Son láminas grandes que se reducían con el filtro de píxel de las armas y salían machacadas. Ahora van en su propia capa con filtro suave y mipmaps. El filtro de armas, enemigos y mundo no cambia. Las esquinas ya no se estiran.
- **Una tipografía.** Cormorant en toda la interfaz, con su negrita real en vez de una engordada que emborronaba las letras pequeñas. También en la rueda y en los avisos de remate.
- **En juego.** Vida y armadura en una línea con medallón, cifra y barra. Arma, munición y petardos en celdas separadas, con la silueta del arma a tamaño legible. Puntos con separador de miles.
- **Avisos.** Jefe, anuncio y poderes se apilan. La calle solo sale cuando no hay nada más urgente. El tiempo restante de Caos ahora se ve en cifras.
- **Menús.** La opción elegida se distingue a primera vista. En ajustes, el nombre queda a la izquierda y el valor a la derecha. Pausa, confirmación y final comparten losa.
- **Móvil.** El mando ya no lleva «MOVER» escrito encima. Las zonas táctiles son las mismas.

Se quita `hud_comic.gd`, el HUD anterior del que heredaba este. Con él dejan de cargarse tres láminas: unos 21 MB de textura y 3 MB de descarga web. Los PNG siguen en el repositorio.

## Dónde está

- `noche/arcade/hud_metal.gd`: paleta, capa, texto, marcos e indicadores.
- `noche/arcade/hud.gd`: composición de cada pantalla.
- `noche/arcade/rueda_deck.gd` y `noche/arena.gd`: tipografía.
- `tools/arcade_web/exportar.py` y `verificar.py`: las láminas sin uso no se exportan.

## Cómo comprobarlo

1. Suites `arcade_retrato`, `arcade_hud_armas`, `arcade_menu`, `arcade_tactil`, `arcade_vertical` y `arcade_deck`.
2. `tools/prueba_arcade_hud_metal.gd` guarda capturas en cuatro formatos.
3. Pendiente: verla en un iPhone, un Android y una Steam Deck reales.

## Al integrar

Reimporta `hud_metal/*.png`: cambian sus mipmaps. Para textos nuevos usa `decor.rotulo` dentro de un marco y `decor.titulo` sobre el escenario, con los colores de `hud_metal.gd`.
