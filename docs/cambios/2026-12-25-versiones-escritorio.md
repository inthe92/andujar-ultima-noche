# Versiones de Windows, Linux y macOS con texturas en alta

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

Seba pide versiones de escritorio al día y las texturas reescaladas para 4K.

- Tres presets nuevos: Windows Arcade, Linux Arcade y macOS Arcade. Los antiguos, de Historia, no cambian.
- `tools/pc/texturas_hd.py` reescala con Real-ESRGAN 33 texturas de la ciudad: ×4 las pequeñas y ×2 las grandes. Los originales del repositorio no se tocan.
- `tools/pc/empaquetar.py` las mete sólo en la copia que se exporta, comprimidas para la gráfica y con filtrado anisótropo. Cada recurso sigue declarando su tamaño de antes, así que los recortes no se mueven.
- Demonios, armas, efectos e interfaz conservan su píxel original: su contorno y su animación dependen de él.
- PC arranca a pantalla completa. F11, Alt+Intro o Ajustes > PANTALLA cambian a ventana.
- La web, Android y la Deck siguen con las texturas de siempre.

## Dónde está

`export_presets.cfg`, `tools/pc/`, `noche/arcade/perfil_deck.gd` y `noche/arcade/menu_principal.gd`.

## Cómo comprobarlo

1. `python3 tools/pc/texturas_hd.py REALESRGAN HD` (unos 40 minutos sin gráfica).
2. `python3 tools/pc/empaquetar.py --godot GODOT --etapa COPIA --salida SALIDA --hd HD`.
3. Pendiente: abrirlas en un Windows y un Mac de verdad y medir FPS.

## Al integrar

Los programas no llevan firma de pago: Windows y macOS avisan la primera vez. Los LEEME explican cómo abrirlos.
