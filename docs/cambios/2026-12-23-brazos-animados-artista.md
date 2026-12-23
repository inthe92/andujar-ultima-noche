# Brazos con animaciones originales de artista

**Fecha** · 2026-12-23
**Rama** · `codex/mountains-escritorio`

El usuario aprobó las mallas artísticas de armas pero no las poses de manos del segundo prototipo. Se sustituye el sistema manual de falanges de la pistola por el conjunto completo de brazos riggeados y animados de Cransh, con guantes y mangas originales. Se utiliza el nodo de anclaje del rig para portar la pistola artística aprobada (Syntaxes of Play); se conservan los clips originales de reposo, marcha, disparo y recarga y una pieza visual de la escena de origen durante la recarga. Para escopeta se importa el recurso de pose de agarre de artista de Cransh/DJMaesen en el GLB redistribuido con atribuciones por cktang88/3d-fps, descomprimido y reducido a 512px. La escopeta de 3Dexter conserva su malla; se oculta la escopeta original del recurso de pose. La pose de escopeta es fija, pues el recurso no incluye clips, y las animaciones de marcha, intercambio y recarga son globales del equipo. El ajuste es únicamente de encuadre, material visual y escala artística, no de reglas de daño/munición. No se ha reutilizado código del juego que redistribuye los modelos.

## Archivos
- `noche/viewmodel/brazos_cransh.gd`: reproducción de clips y montaje artístico de la malla aprobada en el anclaje de la pose.
- `noche/viewmodel/externos/cransh/`: escena y texturas reducidas (512px) con créditos y licencia CC BY 4.0.
- `noche/viewmodel/brazos_escopeta.gd` y `noche/viewmodel/externos/shotgun_pose/`: pose de manos de escopeta del artista con créditos y licencia.
- `noche/viewmodel/vista.gd`: selección de brazos y conexión con los estados visuales existentes.
- `tools/prueba_vista_armas_3d.gd`: prueba en Historia de malla, entrada real, movimiento de muñeca al reproducir recarga y cambio de arma.

## Prueba
Godot 4.7.2 macOS Apple M3 Forward+ Metal: `Godot --path . --script res://tools/prueba_vista_armas_3d.gd -- --centro --solo --historia`. Última integración de pistola: 0 fallos; capturas de reposo, disparo, recarga, escopeta y vertical. Se comprobó también el encuadre con el objeto artístico original como referencia; el arma activa conserva el modelo elegido anteriormente. Pendientes apreciación humana, plataforma Steam Deck y modo cooperativo real. El recurso original de escopeta se descomprimió y verificó en Godot; se conserva su pose sin modificar dedos. El extremo de la manga izquierda queda cerca del límite inferior de pantalla, y aún se debe valorar durante marcha y en pantalla vertical.
