# Bancos tridimensionales de forja y madera
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

El Centro ya tenía 11 instancias del banco de forja en malla, pero con color plano y una antigua escena sprite disponible. Se reemplaza la malla compartida por un banco de 1,88 m, con listones biselados, patas y reposabrazos curvos, volutas de hierro, remaches en relieve y material nocturno con vetas. La antigua escena `Banco.tscn` ahora instancia la misma escena 3D. Se mantienen los 11 nodos, sus transformaciones y colisiones originales. La malla contiene 1936 triángulos compartidos por todas las instancias; se integra con las sombras cercanas.

## Dónde está

Archivos: `noche/objetos/BancoForjaDetallado.res`, `BancoForja.tscn`, `Banco.tscn`, `banco_forja.gdshader`, `noche/objetos.gd`, `noche/ambiente/luces_cercanas.gd`. Regeneración: Godot headless --script res://tools/modelar_banco_forja.gd. El modelo original queda conservado como recurso independiente.

## Cómo comprobarlo

`tools/prueba_bancos_y_bebidas.gd`: 11 bancos 3D, colisiones, escena antigua sin sprite; 0 fallos en Godot 4.7.2 headless y Metal/Forward+. Puestos de Historia: 0 fallos, Inés y ruta de 39 puntos intactas. Terraza: 16 mesas, 64 sillas y 4 sombrillas, 0 fallos. Capturas reales revisadas. Rendimiento Deck pendiente, sin publicar.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
