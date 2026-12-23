# Ajuste de posición visual de pistola y guante

**Fecha** · 2026-12-23  
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Tras revisar la captura de Sebastián se baja ligeramente la malla de pistola respecto al anclaje esquelético de Cransh, para evitar que la empuñadura sobresalga artificialmente por encima del guante. No se altera la pose de los dedos, las otras armas, el disparo ni la cámara del mundo.

## Dónde está

`noche/viewmodel/brazos_cransh.gd`: desplazamiento vertical de la malla visual en el anclaje.

## Cómo comprobarlo

Abrir Historia, recoger la pistola y mirar el guante en reposo y durante recarga. Verificado en Godot 4.7.2, Forward+ Metal: `tools/prueba_vista_armas_3d.gd -- --centro --solo --historia`, 0 fallos; inspección visual real de reposo y recarga.

## Al integrar

Conservar las licencias y animaciones de los recursos artísticos previos. Cambio local, sin exportar ni publicar; el informe de equipo no pudo sincronizar por DNS.
