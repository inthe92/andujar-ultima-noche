# Manos y armas iluminadas por la ciudad

**Fecha** · 2026-12-23  
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se sustituye el relleno visual fijo de la cámara por un rebote suave de intensidad, color y dirección variables. La vista de primera persona recibe el mapa de luz urbana ya actualizado por farolas, apliques, adornos, faros y hogueras. Lejos de la luz conserva un mínimo frío y oscuro para reconocer el arma; cerca de una fuente toma su tono. La oscilación eléctrica se transmite al rebote. Se reduce la autoemisión de los guantes para que no parezcan iluminados por sí mismos. No se añaden focos a las calles ni se toca su iluminación.

## Dónde está

- `noche/viewmodel/vista.gd`: muestreo bilineal CPU del mapa existente cada 0,1 s, posición y mezcla cromática del foco local.
- `noche/viewmodel/brazos_cransh.gd`, `noche/viewmodel/brazos_escopeta.gd`: emisión residual de los materiales de guantes.
- `tools/prueba_luz_vista_armas.gd`: prueba de iluminación en Centro Historia.

## Cómo comprobarlo

Recoger la pistola y acercarse o alejarse de una farola, observando la transición entre tono frío y cálido; cambiar a escopeta. Godot 4.7.2 macOS, Forward+ Metal: 0 fallos; capturas reales en sombra y zona eléctrica con pistola/escopeta. En la prueba, intensidad del relleno pasó de 0,34 en sombra a 1,47 cerca de fuente eléctrica; al oscilar la red, entre 1,38 y 1,72. No es una medición de luminancia de pantalla. Prueba funcional anterior del viewmodel correcta. Steam Deck pendiente.

## Al integrar

No se toca combate, cámara, manos animadas ni salida de luz de la ciudad. El rebote toma una aproximación ambiental del mismo mapa 2D; no constituye iluminación global física ni crea sombras reales adicionales. Los modos sin mapa nocturno mantienen el relleno nominal. No exportado ni publicado; informe previo de equipo sin sincronización DNS.
