# Gritos de demonios diferenciados y música adaptativa

## Qué cambia y por qué
Siete efectos CC0 nuevos de qubodup, cinco familias de voz para los 16 demonios, tres tipos de vocalización (presencia, ataque, derrota), variación sin repetición inmediata y límites globales para no saturar. Las voces se originan en los enemigos mediante siete emisores 3D reutilizables. Los tres temas locales ya autorizados se seleccionan según oleadas ordinarias, élites y final; sin duplicar la pista ni añadir música externa.

## Dónde está
`noche/arcade/voces_zombis.gd`, `banda_sonora.gd`, `voces_cc0/`, `docs/creditos.md`, `tools/prueba_arcade_audio.gd`.

## Cómo comprobarlo
Godot 4.7.2, `tools/prueba_arcade_audio.gd -- --centro --arcade`: 0 fallos, cubre las 16 identidades y tres fases, posicionamiento, límite de simultáneos, pausa y fundido de música.

## Al integrar
Siete OGG HQ CC0, aproximadamente 174 KB adicionales. Mantiene licencias y no modifica las pistas existentes. Prueba acústica humana en Mac/Deck/iPhone pendiente.
