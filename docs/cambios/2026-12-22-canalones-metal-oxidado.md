# Canalones y bajantes con corrosión visible
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se sustituye el gris casi uniforme por pátina de óxido marrón y ocre, islas de pintura descascarillada, bordes y picaduras finas. La corrosión se intensifica cerca del suelo, juntas y abrazaderas; el metal sano conserva algo de brillo y la costra queda mate. Material integrado con la iluminación nocturna, sin añadir texturas pesadas ni luces. Las acometidas finas terminan físicamente en la pared. Se conservan el recuento y lotes de drenajes, posiciones y navegación.

## Dónde está

Archivos: `noche/canalones.gdshader` (parámetro envejecimiento .85), `noche/canalones.gd` (máscara de juntas y acometidas).

## Cómo comprobarlo

Godot 4.7.2 Metal/Forward+: capturas cercanas del óxido revisadas. Headless `tools/prueba_canalones.gd`: 56 canalones, 91 bajantes, 23 servicios, 30 lotes, 0 fallos. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
