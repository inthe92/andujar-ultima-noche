# Destello sin fondo negro en los suministros

**Fecha** · 2026-12-21
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los botiquines, las balas de pistola, los cartuchos y las bengalas mostraban un rectángulo oscuro al brillar. El destello ahora se desvanece hasta dejar ver el suelo o el interior del maletero.

| Antes | Después |
|---|---|
| ![Rectángulo oscuro alrededor de los cartuchos](../capturas/cartuchos-antes.png) | ![Cartuchos con el suelo visible alrededor](../capturas/cartuchos-despues.png) |

## Dónde está

En `noche/suministros/recogida.gd`, la función `brillo` asigna a cada `Sprite3D` el degradado de [brillo.tres](../../noche/suministros/brillo.tres). La intensidad se guarda en la transparencia. Las farolas y el resto de luces conservan su propio material.

## Cómo comprobarlo

1. En Historia, mira el botiquín junto a la ambulancia y la munición junto a las patrullas. Con la llave del agente Ruiz, comprueba también la bengala del maletero. Los bordes deben ser transparentes incluso en el máximo del destello.
2. Se revisaron los cuatro objetos con Godot 4.7.2 y Forward+ en Windows. Las capturas muestran los mismos cartuchos desde la misma posición. La prueba `godot --headless --script res://tools/prueba_historia.gd -- --centro --solo --historia` comprobó el degradado y terminó sin fallos.

## Al integrar

Incorpora el recurso junto con el script. Las capturas de `docs/capturas/` quedan fuera de la importación de Godot mediante `.gdignore`. El cambio visual conserva los controles y los guardados. Queda pendiente comprobar el resultado en macOS y Linux.
