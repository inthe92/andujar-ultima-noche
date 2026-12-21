# Integración de la retirada web con Historia de escritorio

**Origen** · `codex/mountains-escritorio` · [b3b4d4f](https://github.com/inthe92/andujar-ultima-noche/commit/b3b4d4f)

## Qué cambia y por qué

Se incorporó el trabajo de Alberto en `36b8d62` a la versión de escritorio. En esta revisión, la integración fue de `main` hacia `codex/mountains-escritorio`. La rama principal seguía sin los cambios jugables de escritorio.

## Dónde está

Se resolvieron los conflictos de `AGENTS.md`, `README.md`, `docs/legado/cloudflare-pages.yml`, `export_presets.cfg` y `noche/arena.gd`. Se conservó la inicialización de suministros y la pausa al examinar objetos. Se retiraron las llamadas de la sala web y el flujo de Cloudflare.

## Cómo comprobarlo

Se ejecutó `godot --headless --script tools/prueba_historia.gd -- --centro --solo --historia` con `--otro-orden` y, por separado, con `--tactil`. Ambas rutas finalizaron con cero fallos.

## Al integrar

La versión jugable de escritorio se consulta en [su rama](https://github.com/inthe92/andujar-ultima-noche/tree/codex/mountains-escritorio). Comprueba la rama antes de editar y conserva el mapa manual. Las exportaciones previas a esta integración no incluyen la última limpieza de código web.
