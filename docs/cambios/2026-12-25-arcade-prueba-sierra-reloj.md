# Actualizar la prueba de encuadre de la motosierra a su reloj visual

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (9da88bd)

## Qué cambia y por qué

Desde `9da88bd` las seis poses de corte de la motosierra siguen `arcade_anim_sierra`, un bucle visual de 0,32 s, y no el contador `shot` de cada contacto. `prueba_arcade_sierra_encuadre` seguía variando solo `shot`, así que veía siempre la misma pose y fallaba en «Se conservan las seis fases de ataque». Ahora recorre el reloj visual con el gatillo pulsado. Solo cambia la prueba, el juego queda igual.

## Dónde está

`tools/prueba_arcade_sierra_encuadre.gd`.

## Cómo comprobarlo

1. Con Godot 4.7.2 ejecuta `godot --headless --script res://tools/prueba_arcade_sierra_encuadre.gd -- --centro --arcade --solo --tactil`. Resultado esperado: `ARCADE SIERRA ENCUADRE · 0 fallos`.
2. En Linux sin pantalla, sobre `9da88bd`, pasaron 68 de las 69 suites Arcade registradas en `tools/equipo.py` y solo falló esta. Con el cambio pasa con 0 fallos. No se probó en dispositivos físicos.

## Al integrar

Sin efecto en partidas, controles ni recursos. No requiere publicar la web.
