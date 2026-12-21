# Farolas de Alberto y luz HDR en el centro

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los 20 postes que seguían en 2D pasan al modelo de Alberto. Hay 31 postes y dos apliques adaptados del mismo GLB. El hierro y el cristal responden por separado. El halo comparte lote con los demás emisores y el rebote del suelo se recalcula al cruzar el umbral de apagado.

## Dónde está

`noche/centro.tscn`, `centro.gd`, `arquitectura.gd`, `objetos.gd`, `objetos/Farola.tscn`, `objetos/ollerias/`, `apariciones.gd`, `relato.gd` y `ambiente/dispersion.gd`. Ajustar `energia_hdr` en cada instancia y `velo_farol` en el entorno.

## Cómo comprobarlo

`godot --script tools/prueba_atmosfera.gd -- --centro --visita` contó 31 postes, dos apliques y 135 emisores sin fallos en macOS M3. Revisar Ollerías, los apliques y la plaza desde Visita.

## Al integrar

Conservar las transformaciones y los grupos de las instancias al integrar ediciones del mapa. La emisión es HDR interna de Forward+. Falta probar en hardware Windows y Linux.
