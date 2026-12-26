# Licencias: fuera lo que ya no se usa

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Los créditos mezclaban lo que usa Arcade con lo que sólo usa Historia y con cosas que ya no usa nadie.

- `docs/creditos.md` recoge sólo lo que usa el juego publicado, con lo de otros autores primero.
- `docs/creditos-historia.md` recoge lo que sólo usa Historia. Se entrega también con las descargas, porque los dos modos comparten código y parte de esos archivos viajan dentro. Se añaden tres modelos con licencia CC BY que no estaban citados.
- Tres láminas antiguas de armas (`arsenal.png`, `escopeta.png` y `pistola.png`) dejan de ir en las descargas de Arcade, y `arsenal.png` también en la web, donde las otras dos ya no iban. Arcade no las usa, y `arsenal.png` parte de fotogramas de Brutal Doom, que no son libres.
- Se borra el revólver de Berni, que no cargaba nadie.
- El pie de la web queda en dos líneas.

**Freedoom se queda:** de ahí salen todavía los sonidos de las armas y el gesto de provocar, y su licencia obliga a citarlo. Para quitarlo habría que sustituir esos sonidos.

## Dónde está

`docs/creditos.md`, `docs/creditos-historia.md`, `export_presets.cfg`, `tools/arcade_web/` (`aligerar.py`, `exportar.py`, `verificar.py`, `index.html`), `tools/pc/empaquetar.py` y `tools/arcade_deck/empaquetar.sh`.

## Cómo comprobarlo

`python3 tools/taller/taller.py web` exporta sin esas láminas y juega una partida.

## Al integrar

Historia conserva todos sus archivos. No quitar `creditos-historia` de los paquetes mientras compartan recursos.
