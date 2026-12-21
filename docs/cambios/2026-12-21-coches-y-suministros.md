# Cristales, maleteros y suministros 3D

**Origen** · `codex/mountains-escritorio` · [62b268a](https://github.com/inthe92/andujar-ultima-noche/commit/62b268a)

## Qué cambia y por qué

Ahora se puede comprobar si queda munición disparando a una ventanilla. La llave del agente Ruiz abre los maleteros. Las dos bengalas de la misión están en las patrullas de Constitución y Ollerías. Romper un cristal permite acceder al habitáculo y deja el maletero cerrado.

## Dónde está

- `tools/vehiculos.py` genera los modelos de `noche/atrezzo/modelos/`. Conserva los nodos `Tapa` y `Luna0` a `Luna5` en los coches rojos y policiales.
- `noche/partida.gd`, `noche/centro.gd` y `noche/suministros/recogida.gd` resuelven disparos, visibilidad e interacción. `noche/historia.gd` y `noche/diario.gd` controlan la misión.
- Para regenerar los modelos de suministros, ejecuta `tools/materiales_suministros.py`, importa el atlas en Godot y ejecuta `godot --headless --script tools/suministros.gd`.

## Cómo comprobarlo

Dispara una vez contra una luna lateral y acércate por ese lado. Tras hablar con Ruiz, pulsa E detrás de cada patrulla para abrir y otra vez para recoger. En Mac M3 se comprobó que la munición era inaccesible antes del disparo y que el maletero mostraba la bengala al abrirse.

## Al integrar

Las llaves de estado de los coches dependen del nombre y de la posición. La máscara de suministros depende del orden de los vehículos válidos. Si se mueve, renombra o reordena un coche, revisa las partidas existentes y el acceso a la parte trasera de las dos patrullas.
