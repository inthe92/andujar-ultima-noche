# Canalones y bajantes reales de las fachadas
**Fecha** · 2026-12-22
**Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se añaden 56 canalones de media caña abiertos arriba, con labios, soportes y pendiente suave bajo la cornisa; 91 bajantes con codos que salvan los forjados y abrazaderas que las fijan al muro, más 23 conducciones de servicio en fachadas ordinarias. Se utilizan tres pátinas metálicas (zinc, cobre envejecido y gris claro) y el mismo material de luz nocturna del Centro. Los soportales reciben cuatro bajantes adosadas a pilares, no en los huecos transitables. Se respetan los toldos, rótulos, fachadas monumentales y barreras. Los elementos siguen la geometría de los marcadores de fachada. No hay sprites ni nuevos obstáculos de juego.

## Dónde está

Archivos: `noche/canalones.gd`, `canalones.gdshader`, `noche/arquitectura.gd`, `noche/centro.gd` y `tools/prueba_canalones.gd`. Geometría agrupada: 30 lotes de ciudad, 49.796 triángulos, sin caras terminales innecesarias.

## Cómo comprobarlo

Prueba real Godot 4.7.2 Metal/Forward+ y headless, recuento y ubicación de tuberías, codos y soportales: cero fallos. Capturas revisadas a pie de calle. Puestos de Historia: ruta 39 puntos, Inés intacta; soportales: ruta 29 puntos; cero fallos. Rendimiento Steam Deck pendiente. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
