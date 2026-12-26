# Láminas nuevas: cargas, carteles, icono y Steam

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián ha pintado con Gemini nueve láminas con el mismo protagonista encapuchado, el que ya se ve en el panel y en la carreta. Sustituyen a lo que había.

- **Pantallas de carga:** una por mapa (Plaza, Puente, La Subida y Santuario), una para el cooperativo y otra para el arranque, con el logotipo encima. Llenan la pantalla en horizontal y en vertical; en vertical se encuadra lo importante de cada una (`FOCO`).
- **Carteles de elegir mapa:** salen de las mismas láminas. La Subida ya tiene el suyo.
- **Icono:** la cara del encapuchado, en el juego y en la web.
- **Web:** la carga previa al motor y la tarjeta que sale al compartir el enlace.
- **Steam:** portada, imagen ancha y fondo definitivos en lugar de los provisionales.

## Dónde está

- `noche/arcade/recursos_propios/carga/`, `noche/arcade/pantalla_carga.gd` y `noche/portada/inicio.gd`.
- `tools/importar_laminas.py`: cargas, carteles, icono y carga de la web.
- `tools/arcade_deck/montar_imagenes.py`: Steam y tarjeta para compartir.
- Las láminas completas no se suben.

## Cómo comprobarlo

- `tools/prueba_arcade_carga.gd` y `tools/prueba_arcade_menu.gd`.
- A mano: abrir el juego, elegir cada mapa por primera vez y girar el móvil.

## Al integrar

- Las cargas se importan con pérdida (`compress/mode=1`) para que pesen poco: unos 2,6 MB las seis.
- Los paquetes de escritorio y Android llevarán el icono nuevo en la próxima compilación.
