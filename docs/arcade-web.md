# Arcade · publicar en Cloudflare Pages

Publicación exclusiva de `arcade/ultima-resaca`. No se modifica la rama `main` de GitHub, que conserva Mountains. Cloudflare usa su rama de producción **main** y el proyecto `andujar-ultima-noche` (el enlace antiguo se mantiene).

El flujo no publica por cada push: sólo cuando el commit de punta contiene `[publicar arcade]`, o por ejecución explícita `workflow_dispatch` si está disponible. Conserva los secrets de Actions `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN` y variable `CLOUDFLARE_PAGES_PROJECT`. No introduzcas valores secretos en ningún archivo.

## Comprobar antes de publicar

```sh
GODOT=/ruta/a/Godot python3 tools/arcade_web/exportar.py
node --test tools/arcade_web/prueba_carga.mjs
python3 -m http.server 8833 --bind 127.0.0.1 --directory sitio/dist
```

La plantilla requerida es Godot 4.7.2 web sin hilos. El exportador hace una copia temporal de los archivos de juego versionados para cambiar a Compatibility y audio en flujo; el proyecto local continúa en Forward+. Fragmenta los binarios comprimidos en bloques de 2 MiB y verifica hashes, tamaños, descompresión y el índice real cargado por Godot, incluido que **no exista el directorio privado** `noche/arcade/recursos_brutal`. La versión pública conserva las mecánicas, emplea exclusivamente monstruos originales de Andújar y conserva las armas libres de Freedoom (licencia BSD). Los originales Brutal Doom proporcionados por el usuario no se incluyen en el PCK ni en GitHub. El verificador comprueba el arsenal Freedoom, los cinco manifiestos de monstruos propios, todos sus sprites y el audio en el PCK; rechaza monstruos prestados y hojas fuente privadas. La página no carga servicios de terceros, no abre otra entrada del juego y no usa sala cooperativa.

En GitHub comprueba la ejecución de **Publicar Andújar Arcade en Cloudflare Pages** y el enlace de producción del despliegue. Comprueba en sesión pública el título y el juego. La producción se puede restaurar en el historial de despliegues de Pages sin eliminar el proyecto.

La compilación web ajusta además exclusivamente su copia temporal para mantener la noche legible con GL Compatibility (brillo 0,95, contraste 1,06, ambiente 0,31) y sustituye los glifos de flechas de HUD por símbolos compatibles. Se conservan las mecánicas, la geometría y los límites de oleadas. La verificación aborta aunque el motor devuelva código 0 si aparecen errores de script, de parseo o de carga de recursos; el verificador abre la escena de entrada, mapa y atmósfera directamente desde el PCK real.

Prueba visual opcional con Playwright en un Chromium de prueba distinto del navegador personal: `node tools/arcade_web/prueba_navegador.cjs` (requiere Playwright y Chromium instalado). El test solo abre un servidor local, verifica WebGL 2, arranca el aviso, inicia una partida, manda una entrada de teclado y guarda capturas temporales. No mide rendimiento en un dispositivo real.

Doom y sus personajes y marcas pertenecen a sus titulares, incluido id Software. Proyecto fan independiente inspirado en Doom/Brutal Doom, sin afiliación ni respaldo oficial. Los créditos de Freedoom y el aviso BSD se conservan también en los archivos exportados.

En las pantallas táctiles se mantiene una resolución de lienzo acotada y se inicia la interfaz adaptada a pulgares. El archivo `armas_propias.json` sustituye únicamente la presentación visual de las armas con dibujos propios; los demás recursos libres de Freedoom siguen disponibles para completar el arsenal.
