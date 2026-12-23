# Emblema de Andújar Arcade: La Última Resaca

## Qué cambia y por qué

Icono original de romero infernal, calavera dorada bajo capirote rojo y medalla bronce sobre fondo negro. Silueta pixelada de 64 unidades y colores planos, sin tipografía minúscula, marcas ni imágenes de terceros. Legible en pestaña y como acceso desde la pantalla de inicio. No añade servicio en segundo plano, caché offline, permisos ni efectos durante la partida.

## Dónde está

- `noche/arcade/marca/icono.svg`: original vectorial editable; `project.godot` lo utiliza como icono de aplicación de Godot.
- `tools/arcade_web/iconos/`: PNG derivados de 16, 32, 48, 180, 192 y 512 px. Regenerar con `godot --headless --path . --script res://tools/generar_iconos_arcade.gd -- "$PWD/noche/arcade/marca/icono.svg" "$PWD/tools/arcade_web/iconos"`.
- `tools/arcade_web/{index.html,manifest.webmanifest,exportar.py,verificar.py}`: favicon, Apple Touch, metadatos de acceso a inicio, rutas y huellas SHA256 de todos los archivos incluidos, verificación de tamaños PNG y manifiesto.

## Cómo comprobarlo

Godot 4.7.2 rasterizó las seis dimensiones exactas. Revisión visual en fondo oscuro de las variantes pequeñas y grandes. Se ejecutó la etapa real de empaquetado con el último PCK disponible antes del cambio (sin reexportar los recursos del juego). Chromium headless abrió la página de entrada en una ventana de 393×852, comprobó el botón JUGAR, solicitó el manifiesto y decodificó los seis iconos con tamaños correctos. No fue necesario descargar el juego para probar iconos. No se comprobó la creación efectiva de un acceso en iOS ni la apariencia de un nuevo .app exportado.

## Al integrar

Sólo rama Arcade. El siguiente export web incluirá unos 14 KiB de PNG y el manifiesto. El emblema SVG seguirá en el PCK como recurso propio. No se toca la rama original de Mountains ni se publica desde esta tarea. No se promete instalación offline.
