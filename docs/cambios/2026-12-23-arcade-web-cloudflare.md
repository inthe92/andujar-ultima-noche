# Recuperar publicación web para Arcade en Cloudflare Pages

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se recupera el proyecto de Pages existente `andujar-ultima-noche` para publicar Andújar Arcade. GitHub solo ejecuta el flujo en la rama Arcade si se marca explícitamente un commit con `[publicar arcade]`; el despliegue usa la rama de producción de Cloudflare sin cambiar `main` de GitHub. El usuario pidió un aviso de inspiración y de propiedad de Doom. La versión distribuida contiene exclusivamente recursos propios y libres de Freedoom bajo su licencia BSD, cuya licencia y créditos se incluyen accesibles desde la portada. El paquete original de Brutal Doom del usuario queda privado y excluido de Git y el PCK.

## Dónde está
`.github/workflows/arcade-cloudflare-pages.yml`, `tools/arcade_web/`, `docs/arcade-web.md`.

## Cómo comprobarlo
`GODOT=/ruta/a/Godot python3 tools/arcade_web/exportar.py`, `node --test tools/arcade_web/prueba_carga.mjs`. Exportación WebGL2 sin hilos en copia temporal con Compatibility; el ejecutable nativo permanece en Forward+. Fragmentación de archivos en bloques de 2 MiB, hashes y validación del PCK y sus licencias. Antes de integrar Freedoom se comprobó arranque real en Chromium, avance de ola y entrada, sin errores JavaScript/GDScript; SwiftShader dio avisos del controlador y no sirve como medición de rendimiento. Con el arte libre definitivo, exportación real y verificación del PCK correctas: 82 archivos, 80 hashes, 150,5 MB comprimidos en 72 bloques; texturas de armas y ocho monstruos, sonidos, mapa y entrada cargan, y ausencia del PK3 privado confirmada.

## Al integrar
No cambiar la rama `main`, los secrets ni el proyecto Cloudflare existente. Usar el marcador de publicación solo por solicitud del propietario. El historial de despliegues permite recuperar versiones previas. En navegador la iluminación se compensa por diferencias de renderer, no se reactiva niebla ni luces caras. No se garantiza FPS en móviles.
