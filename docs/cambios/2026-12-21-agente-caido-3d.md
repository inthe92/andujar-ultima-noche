# Policía tendido en Ollerías

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

El rastro acaba en el modelo tridimensional de la patrulla, tumbado con una postura asimétrica y una sombra de contacto. La pistola se recoge de forma independiente.

## Dónde está

`noche/suministros/Hallazgo.tscn` contiene `AgenteCaido.tscn`, que instancia `noche/infectados/reparto/Policia.glb`. `agente_caido.gd` permite ver la postura en el editor. `noche/infectados/reparto/personaje.gd` comparte esta postura en la caída de espaldas de los policías.

## Cómo comprobarlo

Seguir el rastro desde Juego Pelotas y observar desde ambos lados. En Godot 4.7.2 con Forward+ sobre M3 se revisaron las capturas del cuerpo y el arma y se comprobó la carga antes y después de recogerla.

## Al integrar

Conservar el nodo AgenteCaido y el esqueleto original. El agente inicial es un elemento de Historia, independiente de Ruiz.
