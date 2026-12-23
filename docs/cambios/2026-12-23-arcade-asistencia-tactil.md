# Ayuda de apuntado táctil

## Qué cambia y por qué
El usuario detectó dificultades de puntería entre jugadores móviles. Se añade una ayuda suave a la cámara de Arcade durante el control de puntería o el disparo táctil, sólo para enemigos visibles dentro de un cono pequeño y a corta distancia. No se mueve la cámara si el jugador no apunta ni cambia la simulación del disparo. Se puede desactivar en pausa.

## Dónde está
`noche/arcade/asistencia.gd`, `noche/arena.gd`, `noche/tactil.gd`, `noche/noche.gd`.

## Cómo comprobarlo
`tools/prueba_arcade_asistencia.gd`: corrección limitada, distancia, línea visible sin paredes, cadáveres, entrada real, pausa y PC sin ayuda.

## Al integrar
Ajuste exclusivo del Arcade táctil, activado por defecto y persistente localmente. No cambia la historia ni los controles del escritorio.
