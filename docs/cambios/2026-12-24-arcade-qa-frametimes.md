# Diagnóstico local de rendimiento
## Qué cambia y por qué
El botón F8 de la edición Mac guarda también los últimos ocho segundos de intervalos de frame, percentiles 50/95/99, máximo y número de tirones superiores a 33 ms. Así una incidencia muestra el problema anterior a la pausa, no sólo los FPS instantáneos. Se añaden draw calls, primitivas y memoria de texturas en ese instante. El buffer es fijo de 1024 muestras numéricas, en RAM, y sólo se guarda en disco al reportar.
## Dónde está
`noche/arcade/qa_local.gd` y la invocación cuando QA está activo en `noche/arena.gd`.
## Cómo comprobarlo
`tools/prueba_arcade_qa.gd` inserta una secuencia controlada con un frame de 35 ms y verifica su presencia en el JSON del jugador antes de la pausa.
## Al integrar
Solo macOS QA; no telemetría ni red. No amplía permisos ni almacena mensajes, identidad o rutas del usuario.
