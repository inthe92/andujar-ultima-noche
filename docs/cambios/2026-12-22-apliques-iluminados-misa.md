# Apliques iluminados de Misa de Sie7e
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los cinco apliques negros existentes sobre el rótulo ahora tienen emisores de geometría real con emisión cálida y cinco SpotLight3D de corto alcance (1,5 m, sin sombras adicionales, desvanecimiento por distancia). Los materiales unshaded del casco antiguo reciben el mismo cono analítico a partir de las coordenadas físicas: ilumina el cartel, friso, paredes y remates inmediatos sin aclarar la ciudad. El letrero conserva la foto original. No se modifican la terraza, geometría, interiores, faroles del soportal ni colisiones.

## Dónde está

Archivos: `noche/soportales.gd`, `soportales.gdshader`, `rotulo_misa.gdshader`, `fachada.gdshader`, nuevo `apliques_misa.gdshaderinc` y `tools/prueba_apliques_misa.gd`.

## Cómo comprobarlo

Verificación Godot 4.7.2 headless y Metal/Forward+: cinco focos y cinco bombillas, materiales receptores, posiciones coordinadas, alcance y orientación; cero fallos. Capturas comparativas con los focos apagados y encendidos, sin tocar las demás luces. Soportales con ruta de 29 puntos y cero fallos. No se ha medido rendimiento en Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
