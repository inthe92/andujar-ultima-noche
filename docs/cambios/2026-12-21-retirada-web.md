# Retirada de la versión web

**Origen** · `main` · [36b8d62](https://github.com/inthe92/andujar-ultima-noche/commit/36b8d62) · Alberto

## Qué cambia y por qué

El desarrollo continúa en escritorio. Alberto retiró el despliegue automático a Cloudflare Pages, la sala de navegador y las herramientas exclusivas de la web. El multijugador nativo sigue separado de Historia.

## Dónde está

Se eliminaron `.github/workflows/cloudflare-pages.yml`, el antiguo perfil web de `export_presets.cfg` y los scripts web de `tools/`. Se ajustaron `noche/arena.gd`, `noche/inventario.gd`, `noche/diario.gd` y otros scripts. Las licencias se documentan en `docs/creditos.md`.

## Cómo comprobarlo

Se revisó el diff de Alberto. El flujo de Cloudflare ya no está en la rama. Las pruebas de Historia se hicieron después de la integración en la rama de escritorio.

## Al integrar

Conserva los perfiles nativos añadidos en escritorio. El archivo de perfiles que eliminó este commit solo configuraba la web.
