# Voces 3D de los infectados en Historia

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los infectados humanos emiten voces desde la boca según detección, patrulla, ataque, mordisco, herida y muerte. Tres canales compartidos, atenuación por distancia, filtrado tras paredes y silencios de 8 a 14 segundos entre voces ambientales. Se eliminan los gritos duplicados de Historia. Sin cambios en IA, mapa o modos anteriores.

## Dónde está

`noche/infectados/voces.gd`, `noche/relato.gd`, `noche/arena.gd`, `noche/infectados/agente_3d.gd`, `noche/infectados/reparto/personaje.gd` y `tools/prueba_voces.gd`. Ficha en `docs/memoria/tareas/voces-infectados.md`.

## Cómo comprobarlo

`godot --headless --script tools/prueba_voces.gd -- --centro --solo --historia` pasó en macOS. Se midió señal a 12 m, tres emisores, oclusión, cambios de fase, pausa, silencio, diálogo y reinicio. Añadir `--muestra` genera una secuencia de prueba con fases dirigidas en `revision/voces-ollerias.wav`.

## Al integrar

Integrar junto a las muestras y sus créditos. Los eventos se leen al presentar la simulación. Queda valorar la mezcla con altavoces de Steam Deck.
