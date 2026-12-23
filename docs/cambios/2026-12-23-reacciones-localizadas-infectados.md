# Reacciones localizadas de infectados de Historia

**Fecha** · 2026-12-23  
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los impactos ficticios conservan su posición y dirección para distinguir torso, cabeza, brazo y pierna izquierda/derecha según la orientación de cada infectado. El personaje se desplaza brevemente en la dirección del golpe, respetando la navegación y los obstáculos, y la reacción se añade a los huesos usados por su animación. Un impacto no letal en una pierna puede derribar al humanoide vivo: cae de lado, permanece sin atacar y se incorpora en aproximadamente 1,85 s; en un rincón estrecho se vencen las rodillas sin girar el cuerpo hacia el muro. Si muere tendido, permanece en esa postura. Se impide que una sucesión de impactos reinicie indefinidamente el derribo. Es una reacción esquelética estilizada, no ragdoll completo ni hitboxes exactas de cada hueso. Se conserva el daño existente, el cadáver del prólogo y el modo Arcade/cooperativo. El tamborilero especial mantiene su animación de ataque, con empuje sin derribo específico.

## Dónde está

- `noche/partida.gd`: clasificación de contacto a partir del punto de impacto, límites del obstáculo y volumen aproximado reducido del caído.
- `noche/infectados/mordisco.gd`: dirección de empuje, estado de caída viva, recuperación y zona afectada.
- `noche/infectados/reparto/personaje.gd`: poses óseas por extremidad y caída de modelo, y continuidad al morir tendido.
- `tools/prueba_reacciones_localizadas.gd`.

## Cómo comprobarlo

Abrir Historia, recoger la pistola y probar impactos en un brazo, torso y pierna de un policía 3D. Una pierna puede hacerlo caer sin darlo por muerto; se levantará si sigue con vida. La malla de contacto es aproximada. Godot 4.7.2 macOS: focal headless y real Forward+ Metal 0 fallos; capturas de brazo, caída, suelo e incorporación, verificación de pelvis cerca del suelo y empuje sin cruzar obstáculos. Pruebas de combate y prólogo reanimado, guardado del cadáver y cadencia de pistola, 0 fallos. El recorrido completo de Historia alcanza embarque con 21 bajas y 70 de vida en el último punto; persisten dos aserciones heredadas (aparición ambiental de Ollerías y número de guardias). No se cambian los índices de guardado, la postura durante el derribo se reinicia al cargar como otros estados de ataque transitorios. Steam Deck y sensación de juego manual por validar.

## Al integrar

Preservar ambos cambios de armas y combate. No publicado ni exportado; el informe inicial no se sincronizó por DNS. Sin recursos externos nuevos.
