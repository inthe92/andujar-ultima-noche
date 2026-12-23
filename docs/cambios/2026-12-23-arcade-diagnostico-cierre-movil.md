# Diagnóstico local de interrupciones y limpieza de referencias

## Qué cambia y por qué
Si Safari interrumpe el juego, ahora queda una pequeña fotografía local de la última oleada cada 10 segundos: enemigos vivos, pendientes, entidades totales, tiempo y FPS; memoria de texturas/estática cuando el motor la informa. Al regresar se muestran estos datos si la sesión anterior pareció interrumpida. Esto ayuda a distinguir una oleada detenida, degradación gradual o pérdida del contexto WebGL. No hay telemetría ni peticiones de red. También se depuran las referencias de sonidos de enemigos desaparecidos junto con las tablas de efectos ya acotadas.

## Dónde está
`noche/arena.gd`, `noche/impactos.gd`, `tools/arcade_web/arranque.js`, `index.html`, `prueba_carga.mjs`.

## Cómo comprobarlo
`node --test tools/arcade_web/prueba_carga.mjs tools/arcade_web/prueba_gyro.mjs` prueba el diagnóstico local y pérdida de contexto. `godot --headless --path . --script tools/prueba_arcade_rendimiento.gd -- --centro --arcade --solo` verifica que las piscinas de efectos continúan acotadas tras 200 bajas.

## Al integrar
No cambiar la resolución 900p predeterminada. Se mantiene la opción 720p. La medición de memoria y los síntomas de Safari no prueban por sí solos un cierre del proceso: el informe físico de iPhone sigue pendiente si el fallo se reproduce.
