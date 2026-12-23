# Derribo articulado de los infectados

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Sustituye el vuelco rígido de la reacción anterior, rechazado visualmente. La cadera pierde altura, la pierna alcanzada cede, el torso se pliega, los brazos buscan el apoyo y el cuerpo acaba tendido hacia delante. La recuperación tiene una secuencia diferente: se repliega una pierna y se recupera altura. Se mantiene la escala y orientación del nodo raíz; la pose procede del esqueleto, no de girar el personaje entero. El derribo ocupa 2,65 s. En un espacio estrecho se limita a arrodillarse. No se reinicia por impactos sucesivos; si muere en ese estado queda tendido.

Referencia conceptual: documentación oficial de Resident Evil 2 sobre enemigos derribados y movilidad reducida (https://blog.playstation.com/2019/01/25/from-raccoon-city-with-love-14-tips-to-survive-resident-evil-2/). Los vídeos consultados no se reprodujeron aquí; no se ha copiado una animación de Capcom. No es ragdoll físico.

## Dónde está

- `noche/infectados/reparto/personaje.gd`: claves temporales, articulación de pelvis, cinemática de apoyo, compensación de suelo.
- `noche/infectados/mordisco.gd`: temporización, volumen y espacio disponible.
- `tools/prueba_reacciones_localizadas.gd`: regresión de apoyo de pelvis, orientación de modelo, muerte, recuperación y daño.

## Cómo comprobarlo

Godot 4.7.2 Forward+ Metal en el Mac, Historia: prueba localizada 0 fallos; pelvis a 0,20 m durante la postura tendida; capturas de las fases comprobadas visualmente. Pendiente prueba manual del jugador y Steam Deck.

## Al integrar

Reemplaza la animación lateral documentada en 2026-12-23-reacciones-localizadas-infectados.md. Mantener el resto de reacciones, cadencia y prólogo. Aún no publicado ni exportado.
