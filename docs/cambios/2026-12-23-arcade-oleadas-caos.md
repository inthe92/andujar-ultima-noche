# La última resaca — primera versión arcade de oleadas

**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El lanzamiento por defecto entra en un arcade independiente, sin misiones, diálogos narrativos, inventario ni campanas obligatorias. Plaza de España como inicio; oleadas de 17, 22, 27... enemigos, apariciones graduales en la componente transitable, límite de 36 simultáneos. Los infectados persiguen al jugador incluso si pierde su línea de visión, rodeando la geometría del mapa. Cada quinta oleada añade 8 enemigos y mayor velocidad de aparición. Rachas de 3,7 s, multiplicador de puntuación hasta ×6, bonificación por oleada, modo Caos de 8 segundos por cada ocho bajas encadenadas (munición gratuita, disparos más rápidos y doble puntuación). Se recupera vida/munición al avanzar; armas accesibles desde el inicio: pistola, escopeta, arma automática, motosierra y hacha. Récord local en el directorio Arcade. Se desactiva la niebla volumétrica y de profundidad y se aumenta la claridad, saturación y luz de ambiente sin eliminar la arquitectura original.

## Dónde está
- `noche/arcade/director.gd`, `noche/arcade/hud.gd`, `noche/arcade/vista_brutal.gd`.
- `noche/arena.gd`, `noche/partida.gd`, `noche/armas.gd`, `noche/noche.gd`, `noche/viewmodel/vista.gd`.
- `noche/ambiente/atmosfera.tres`, `noche/ambiente/dispersion.gd`, `noche/centro.tscn`, shaders de fachadas y atrezzo.
- Los sprites y sonidos de Brutal Doom aportados se cargan localmente con alternativa visual si faltan; **no se suben a Git ni se distribuyen** a falta de una licencia general de redistribución, véase la nota específica y el importador.

## Cómo comprobarlo
Abrir `Jugar.command` o F6/F5 desde el proyecto Andujar-Arcade; Intro, clic o A inicia la partida. WASD/ratón, teclas 1–5, Q cambia, R recarga, P pausa; mando izquierda/derecha, gatillo derecho y botones superiores, A salto, X recarga. Verificación headless de dos olas completas por disparos, 39 bajas y puntuación, sin campaña, generación transitable, capacidad acotada, modo Caos. Capturas reales en Metal con los recursos locales. Pendiente equilibrado en juego manual largo y prueba física Steam Deck.

La comprobación de equipo selecciona las pruebas Arcade al trabajar en ramas arcade/ y mantiene las pruebas narrativas en las demás ramas.

## Al integrar
No mezclar esta rama con Mountains ni publicar la demo web. Mantener los recursos de terceros fuera de Git. No se altera el directorio o las partidas del survival horror.
