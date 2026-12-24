# Señales de armas
## Qué cambia y por qué
Cada arma recogible tiene un pentagrama rojo rodeado de un círculo en el suelo y una columna cilíndrica semitransparente que se desvanece arriba, inspirada en los indicadores de misión clásicos. La munición, botiquines y secretos no reciben señal. No hay luces ni partículas: una única MultiMesh de siete instancias y dos superficies compartidas; respeta la profundidad del mundo. La señal desaparece al recoger el arma y vuelve cuando se recoloca la herramienta de remate.
## Dónde está
`noche/arcade/pickups.gd`; además se filtran primero las posiciones válidas de secretos lejanas al nuevo inicio, conservando las cinco.
## Cómo comprobarlo
`tools/prueba_arcade_pickups.gd`: comprobación de señales activas, geometría, visibilidad, recogida, transición a la iglesia y reinicio; también cinco secretos. Revisión visual en dispositivo pendiente.
## Al integrar
Solo Arcade. Sin dependencias ni recursos externos, sin cambios de HUD ni daño.
