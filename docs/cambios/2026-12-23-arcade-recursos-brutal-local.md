# Vista de armas 2D opcional de Arcade con recursos locales

**Fecha** · 2026-12-23
**Rama** · `arcade/ultima-resaca`

## Qué cambia y por qué

El usuario aportó un archivo local RAR de Brutal Doom v21 para experimentar con los recursos visuales de las armas de Arcade. El módulo independiente carga sprites PNG originales como vista de primera persona, conserva los desplazamientos `grAb` de sus fotogramas y las secuencias de reposo, ataque, recarga y cambio, con balanceo de marcha. El módulo sólo selecciona imágenes según estados existentes; no implementa ni importa reglas, código DECORATE, lógica de combate o scripts de Brutal Doom. No modifica la Historia ni otro checkout.

## Recursos y licencias

El archivo RAR aportado tenía 80.852.998 bytes; incluía `brutalv21.pk3`, manual RTF y changelog. Dentro del PK3 se encuentra `DetailedCredits.txt`, solicita acreditación de los autores e identifica numerosos recursos derivados y de terceros, pero no establece una licencia general de redistribución válida para todos ellos. Ejemplos: Sgt Mark IV, Mike12, Adrian Carmack/id Software, DoomNukem, JoeyTD y otros. Por ello **no se incorporan al repositorio ni se distribuyen en ningún export**. Se extraen localmente sólo 111 PNG y 9 sonidos; la ruta `noche/arcade/recursos_brutal/` está ignorada en Git y contiene `.gdignore`; incluye créditos originales y manifiesto de offsets. El código de la vista no contiene estos recursos. Si no existen, el juego puede usar su representación anterior. La prueba es exclusivamente local; para lanzamiento o redistribución se requieren recursos propios o con licencias adecuadas.

## Dónde está

- `tools/importar_brutal_local.py`: genera la carpeta local desde RAR/PK3 aportado por el usuario, con `bsdtar` en macOS, PNG originales sin recomprimir y audio OGG/WAV seleccionado. No extrae la totalidad del mod ni instala ejecutables.
- `noche/arcade/vista_brutal.gd`: vista independiente; `disponible(kind)` informa de la presencia de datos locales. `dibujar(hud, weapon, gun, w, h, y, clock, steps, velocidad, tactil)` devuelve `false` si falta el recurso, permite fallback. `sonido(nombre)` carga audio bajo demanda, no lo reproduce automáticamente.
- Alias visual de las cinco ranuras existentes: 0 pistola; 1 escopeta; 2 motosierra; 3 hacha; 4 fusil. Sólo presentación; no redefine catálogo ni mecánicas. Audio disponible: `pistola`, `escopeta`, `fusil`, `cerrojo`, `cartucho`, `cargador`, `sierra_loop`, `sierra_idle`, `hacha`.
- `tools/prueba_vista_brutal.gd`: escena aislada real con CanvasItem y el módulo de sprites.

## Cómo comprobarlo

En Godot 4.7.2 macOS Apple M3 Forward+ Metal: `Godot --path . --script res://tools/prueba_vista_brutal.gd` (también `--headless`). Carga todos los grupos, comprueba cambio de fotogramas por estado, dibujo real y clips de audio. Pruebas iniciales headless y gráficas: 0 fallos; capturas de reposo y ataque de cinco ranuras, tres recargas y formato vertical. Prueba adicional de fallback con directorio inexistente: 0 fallos. Integración validada en la escena real Arcade con capturas Metal y armas en movimiento. No se ha publicado ni exportado la prueba local. Pendiente resolución de licencias para cualquier distribución pública.

## Al integrar

Conservar la exclusión de los recursos locales y el fallback del módulo. No publicar ni redistribuir recursos de terceros sin licencia adecuada.
