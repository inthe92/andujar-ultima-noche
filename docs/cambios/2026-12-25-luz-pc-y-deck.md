# Luz y ambiente para PC y Steam Deck, con FSR 2

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

Seba pide que en PC sea espectacular y que la Deck tenga su modo optimizado. Sólo afecta a las versiones con Vulkan; la web y el móvil no cambian.

- Suelo mojado con estelas de luz y reflejos, sombras de contacto, bruma baja, ascuas, contraluz rojo y relámpagos lejanos.
- Los proyectiles de los jefes iluminan la plaza.
- PC tiene un nivel propio, ULTRA. La Deck parte de ALTOS y su escalera baja efectos y resolución antes de perder los 90 FPS.
- Ajustes: EFECTOS y ESCALADO (FSR 1 o FSR 2). FSR 2 viene puesto en PC y FSR 1 en la Deck, que es más barato.

## Dónde está

`noche/arcade/luces_nativas.gd`, `luces_nativas.gdshader`, `acabado_nativo.gdshader`, `perfil_deck.gd` y `menu_principal.gd`.

## Cómo comprobarlo

1. `tools/prueba_arcade_deck.gd -- --arcade --centro --deck`.
2. Capturas del motor con Vulkan por software.
3. Pendiente: medir FPS en una Deck y en un PC con gráfica. Aquí no hay GPU.

## Al integrar

Los niveles y el orden de los escalones están en `perfil_deck.gd`.
