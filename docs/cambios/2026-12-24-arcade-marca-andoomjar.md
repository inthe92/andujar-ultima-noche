# Andoomjar · Una romería infernal

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (`f86a2bb`)

## Qué cambia y por qué

El Arcade se llama **Andoomjar** y su subtítulo en español es **Una romería infernal**. Se integra la portada de 2048 × 1152 autorizada por Sebastián, con el lema que forma parte de su dibujo («Hell comes to Andújar»), sin recortes ni recompresión. La pantalla de carga y la página pública muestran ese arte completo; el juego conserva sus controles. El icono nuevo es también la ilustración exacta de Sebastián: únicamente se vuelven transparentes los blancos unidos a las cuatro esquinas externas (143 778 píxeles de los 4 194 304 del original antes de reducir). El interior no se somete a sustitución, relleno ni redibujo.

## Dónde está

- `project.godot`, `export_presets.cfg`: nombre visible; los nombres de proyecto/directorios internos e identificadores de instalación se conservan para no perder registros ni partidas.
- `noche/arcade/marca/portada.jpeg`, `noche/portada/inicio.gd`: original exacto de portada, visible en la carga mediante ajuste de proporciones; el mapa sigue cargándose del mismo modo.
- `noche/arcade/marca/icono_hd.png`, `tools/arcade_web/iconos`: icono 1024 × 1024 y sus seis tamaños web, PNG con alfa. `tools/importar_icono_andoomjar.swift` aplica una máscara conectada sólo a los blancos exteriores. El original JPEG de 2048 × 2048 se conserva junto a las fuentes de arte del usuario.
- `tools/arcade_web/index.html`, `manifest.webmanifest`, `exportar.py`: portada adaptable, título/metadatos y copia del JPEG al paquete web. Se preservan el arranque, el enlace Android, el identificador de PWA, la caché y la URL.
- `noche/arcade/qa_local.gd`: el rótulo de la incidencia copiada refleja la marca nueva.

## Cómo comprobarlo

- Godot 4.7.2: importación y ejecución headless de la escena de carga con una escena de mapa mínima (transición completada, sin fallos de script o recursos). La portada completa en el HUD jugable se integra con el checkpoint de forma independiente.
- HTML/manifest: comprobados título y subtítulo, dimensiones originales y `object-fit:contain`, ambos controles, IDs/ruta de PWA y directorio de guardados sin cambio. JPEG SHA256 `111eaa85a384500bf657ee82a23065facef5015c5ed6424f7c633ff5ad6a8402`.
- Inspección visual del icono a 512 y 48 px: la cara, el sombrero, el fondo y el nombre conservados, fondo externo transparente. `sips` confirma alfa y dimensiones.
- Pendiente en la integración conjunta: arranque completo web/nativo y APK firmado con el nuevo nombre; prueba física Android.

## Al integrar

No cambiar el dominio, `user://`, el nombre de la caché de navegador ni el identificador de Android. No cambia la rama de Historia. Mantener el APK de la publicación anterior hasta que exista el nuevo y comprobar después la descarga web. Las modificaciones del HUD y las oleadas pertenecen al cambio de checkpoint y se integran aparte; el JPG de portada se incorpora sólo aquí.
