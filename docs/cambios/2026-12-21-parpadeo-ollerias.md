# Aviso luminoso del primer encuentro

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

En Historia, después de recoger la pistola y del corte inicial, la primera línea de visión a 20 m del zombi inicia tres bajadas de luz escalonadas durante 3,6 s. El reloj de Historia y el punto de contacto quedan en la partida. No altera la detección del enemigo.

## Dónde está

`noche/historia.gd`, `noche/relato.gd`, `noche/portada/archivo.gd`, `tools/prueba_historia.gd` y `tools/prueba_parpadeo.gd`.

## Cómo comprobarlo

`godot --script tools/prueba_parpadeo.gd -- --centro --solo --historia` registró cuatro postes a 20 m, recuperación completa y sin repetición al volver. Los recorridos de Historia con `--otro-orden` y `--tactil` y la prueba de cuerpos pasaron.

## Al integrar

Requiere los grupos de los postes 3D. Las partidas anteriores usan el valor inicial de evento pendiente si aún están en este tramo. Si cambia la patrulla, revisar el eje entre la pistola y el primer enemigo.
