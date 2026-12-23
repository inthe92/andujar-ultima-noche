# Apuntado inestable de Historia

**Fecha** · 2026-12-23  
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

El jugador del modo Historia es menos preciso al andar, correr, girar deprisa, estar cansado o recibir daño. La retícula deriva suavemente y se abre con la inestabilidad; el eje efectivo de los disparos ficticios coincide con ella. No se sortea un desvío invisible. La estabilidad se recupera progresivamente durante aproximadamente uno o dos segundos quieto y descansado. El conjunto visual de arma y manos acompaña la deriva de forma discreta, sin mover toda la cámara salvo el retroceso previo. Las herramientas, Arcade y cooperativo conservan el comportamiento anterior.

## Dónde está

- `noche/partida.gd`: estado de estabilidad, oscilación continua y dirección ficticia efectiva únicamente en Historia.
- `noche/noche.gd`: retícula proyectada sobre esa dirección y apertura visual.
- `noche/viewmodel/vista.gd`: movimiento visual del conjunto 3D.
- `tools/prueba_apuntado_historia.gd`: comprobación independiente de estabilidad y proyección.

## Cómo comprobarlo

Abrir Historia, recoger la pistola, apuntar quieto, caminar, correr, girar y detenerse. La retícula se desplaza gradualmente y recupera estabilidad. Comparar con Travesía/Arcade y mandos.

Godot 4.7.2 macOS: prueba focal headless y gráfica Metal, 0 fallos; retícula coincide con eje efectivo y es visible en vertical. Regresión de combate 0 fallos. El recorrido automatizado completo alcanza el embarque con 20 bajas y 65 de vida en el último punto, frente a la prueba anterior de 27 bajas y 100 de vida; las dos aserciones heredadas (aparición ambiental y número de puestos sanitarios) persisten. Esta diferencia no sustituye a la prueba humana. Pendiente sensación real con Steam Deck.

## Al integrar

No se cambia el formato de red/guardado, la geometría, los recursos de artistas ni la sensibilidad base. Trabajo local, no publicado. Informe de equipo ejecutado; DNS no permitió comprobar el remoto.
