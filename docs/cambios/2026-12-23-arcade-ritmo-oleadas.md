# Ritmo de las oleadas

## Qué cambia y por qué
El director ya no lanza todos los grupos con una cadencia metronómica. Cada oleada mezcla ráfagas de 1–6 enemigos, tres patrones de intervalos cortos/largos y descansos breves. Cuando no queda ningún enemigo y hay pausa suficiente se muestra «RESPIRA · PRÓXIMO GRUPO». La planificación conserva la ventana de 53 s de aparición de normales, la tregua de 3,2 s tras jefe, la composición y el total de enemigos: 1249 apariciones en 20 olas. El último lugar sigue reservado al jefe; la ola 20 inicia en San Miguel y después continúa el modo infinito. La pausa nunca corta una horda aún viva.

Si un grupo no cabe bajo el límite de 36 actores o no encuentra espacio de aparición, se completa en un intento breve: no se pierde ninguna plaza ni se impone el siguiente descanso antes de completarlo. Si falla el muestreo aleatorio de nodos, se agotan de forma determinista los cercanos antes de ampliar el radio de búsqueda hasta 55 m, siempre libre, navegable y separado de otros enemigos. Esto evita que barrios estrechos dependan de acertar unos pocos nodos entre los 1993 disponibles.

## Dónde está
`noche/arcade/director.gd`; `planificar_grupos`, `terminar_grupo`, `actualizar` y `punto`. No se modifican economía, armas, score, arte, IA de los enemigos ni controles. El máximo de dos cofrades pesados vivos y dos apariciones por ola se conserva.

## Cómo comprobarlo
`godot --headless --path . --script res://tools/prueba_arcade_ritmo.gd -- --centro --arcade --solo` — 8 comprobaciones sin fallos, simulación ideal determinista de 1187,25 s (19m47), 20 jefes, 1249 bajas, transición iglesia, infinito, cap y grupos pendientes. `prueba_arcade_zonas.gd` — 10 barrios × 5 semillas, 50 pruebas de grupo cercano sin errores. `prueba_arcade_olas.gd` — dos olas completas mediante disparo simulado, 39 bajas y cap intacto. Incluido en `tools/equipo.py`.

## Al integrar
Duración ideal acelerada: cada grupo se elimina inmediatamente; no equivale a un tiempo real de partida humana. Falta validar con jugadores que las pausas de los primeros minutos permitan explorar/recargar sin sentirse vacías. Los cambios no deben modificar el nuevo sistema de economía/score que integra otra tarea; mantener esos bloques de `baja` y `tras_tick` al fusionar.
