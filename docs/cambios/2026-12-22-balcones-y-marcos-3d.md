# Balcones, marcos y miradores en volumen real
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se añaden 510 balcones en volumen con losas, ménsulas, barandillas de forja, laterales y motivos ornamentales; 644 marcos de ventana, cinco miradores verdes extruidos con su textura original en la cara delantera y laterales, y 336 jardineras de bajo poligonaje. Se reconstruye mediante UV la pintura oculta por las barandillas originales para que no queden las dos dibujadas a la vez. Vidrios y luces siguen sus ventanas, especialmente los miradores: se usan máscaras de cristales para no iluminar el friso. Se eliminan los voladizos horizontales genéricos que duplicaban los balcones; las bajantes permanecen adosadas al borde del paño. Se conservan toldos y rótulos existentes. El puente de soportales conserva su galería real.

## Dónde está

Archivos: `noche/balcones_3d.gd`, `balcones_3d.gdshader`, `relieve_fachada.gdshaderinc`, `fachada.gdshader`, `arquitectura.gd`, `centro.gd`, `canalones.gd`. Piedra, forja, madera y vegetación se agrupan por sector en un solo material, sin nodos individuales para cada barra.

## Cómo comprobarlo

Validación real Godot 4.7.2 Metal/Forward+ y headless, `tools/prueba_relieve_urbano.gd`: 510 balcones, 644 marcos, 5 miradores y 336 macetas; 0 fallos. Capturas revisadas. Tránsito por soportales y terraza, y puestos de Historia, intactos. Rendimiento Steam Deck pendiente. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
