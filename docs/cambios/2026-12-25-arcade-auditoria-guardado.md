# Conservar puntos de control tras actualización del mapa

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (7e33722)

## Qué cambia y por qué

Seleccionar Continuar con un guardado estructuralmente válido pero con posiciones antiguas borraba silenciosamente el único archivo y empezaba desde cero. Ahora se emparejan recogidas, objetos y barriles preservando identidad y estado: primero coincidencias exactas y luego una sola opción cercana de hasta 2 m. Si no se puede emparejar todo sin ambigüedad, se conserva el guardado y se muestra aviso en el título. El usuario decide si inicia una partida nueva. No se repone una recogida consumida para resolver el conflicto.

## Dónde está

`noche/arcade/checkpoint.gd`, `noche/arena.gd`, `tools/prueba_arcade_checkpoint_compatible.gd`, `tools/equipo.py`.

## Cómo comprobarlo

Godot 4.8 headless, en guardado aislado: una recogida desplazada 1 m mantiene oleada 3, 63 de vida y recogida consumida. Una desplazada 100 m no se puede asociar; no arranca una partida ni borra nada, y se verifica el contenido anterior. Cuatro comprobaciones, 0 fallos. Repetir prueba checkpoint normal y menú. Falta comprobar persistencia real de iOS Safari.

Revalidado en macOS con Godot 4.7.2: 19 suites dirigidas (ritmo, congelación, checkpoint, menú, cadencia, FPP, pistola, ballesta, demonios, muertes, jefes, cofrade, HUD, entradas de remate, táctil y vertical), todas sin fallos. Exportación pública pendiente de CI.

## Al integrar

Compatible con versión 1 del guardado. No se modifica la estructura persistida. No se altera Historia. No sustituir guardados reales en pruebas.
