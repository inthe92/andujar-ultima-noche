# Ragdoll de muerte por gravedad

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Cuando un infectado humanoide muere, se captura la pose esquelética exacta, se elimina el control de animación y se simulan las articulaciones a 60 Hz por gravedad de 9,81 m/s². Las restricciones de distancia mantienen los segmentos, los pares de hombros y caderas conservan forma, existen límites de flexión y separación entre extremidades y torso. Los contactos usan el suelo, desniveles y obstáculos de Centro; la fricción disipa el movimiento y el cadáver conserva la pose resultante. No se rota el modelo entero ni se reproduce una animación de caída. La muerte queda separada del derribo no letal, que conserva su animación de recuperación. Las palomas mantienen su reacción original. El tamborilero también detiene su animación y sonido. El cadáver del prólogo sin reanimar no cambia. Transcurridos 1,15 s se fija el resultado y se conserva la reacción al contacto del jugador que ya tenía el juego. Los gusanos de los marcados se generan cuando acaba el derribo mortal.

## Dónde está

- noche/infectados/ragdoll.gd: PBD, contactos y reconstrucción del esqueleto.
- noche/infectados/reparto/personaje.gd y noche/infectados/agente_3d.gd: conexión al morir.
- noche/partida.gd, noche/relato.gd: duración y transición a cadáver que responde al roce.
- tools/prueba_ragdoll.gd, prueba_cuerpos.gd, prueba_parasitos.gd: regresiones.

## Cómo comprobarlo

Godot 4.7.2 macOS Forward+ Metal: muerte real en plaza, pelvis inicial 0,92 m, a 0,27 s 0,50 m, en reposo a 0,18 m. Error máximo de longitud final 2,6 mm; cero articulaciones bajo el suelo, cero fallos. Captura visual y vídeo real. En la primera revisión de la implementación, pruebas de cadáveres, parásitos, guardado de cadáver y reacciones localizadas correctas; repetir después de integración y comprobar esquinas, diferentes animaciones y rendimiento real Steam Deck. Es ragdoll posicional simplificado, no un conjunto de RigidBody3D; no garantiza colisión exacta de cada triángulo de la piel.

## Al integrar

Conserva las reacciones anteriores no letales, no altera Arcade/coop ni guarda instancias físicas. No publicado/exportado.
