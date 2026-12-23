# Peregrino gigante

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

El modelo de peregrino/cofrade del bastón pasa de 2 a 3 metros de altura corporal, con 170 puntos de vida en Historia (antes 64–72) y menor desplazamiento al recibir impactos. Se adapta el radio corporal, el volumen alcanzable, la postura tendida, el alcance visual y jugable de su ataque, inclinación del bastón al extenderse y la vista previa editable. Mantiene el daño previo del ataque y la posibilidad de esquivar; policías, sanitarios, palomas, tamborilero y otros modos conservan sus tamaños y salud. La navegación del gigante exige mayor espacio frente a paredes y demás infectados.

## Dónde está

noche/infectados/mordisco.gd, noche/historia.gd, noche/infectados/reparto/personaje.gd, noche/punto_enemigo.gd, noche/partida.gd, noche/infectados/trafico.gd, tools/prueba_peregrino_gigante.gd.

## Cómo comprobarlo

Godot Mac M3 Forward+ Metal: altura 3 m, salud 170 contra 90 de agente rápido, impacto probado reduce la vida del peregrino a 145 conservando al policía intacto. Prueba focal 0 fallos; prueba de reparto, incluidas estocada visible, daño de 12, posibilidad de esquiva, sanitario, ave y bajas: 0 fallos. Captura visual a altura de ojos. Pendiente equilibrar munición y dificultad mediante recorrido humano completo y comprobar Steam Deck.

## Al integrar

Mantener dimensiones de contacto y modelo sincronizadas; no publicado/exportado.
