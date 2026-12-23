# Estabilidad táctil y diagnóstico local de reinicios

## Qué cambia y por qué
El usuario informó de un reinicio tras elevar la resolución a 1080p. El arranque revisado no contiene recargas automáticas de página durante el juego. La causa exacta no está confirmada sin registros del dispositivo. Se usa 900p por defecto (aprox. 31% menos píxeles que 1080p), se evita recrear buffers por variaciones de hasta 3% del viewport y se mantiene la resolución alta con `?calidad=1080` y la opción estable `?calidad=720`.

## Dónde está
`tools/arcade_web/arranque.js`, `tools/arcade_web/index.html`, `tools/arcade_web/prueba_carga.mjs`.

## Cómo comprobarlo
Pruebas Node de arranque, orientaciones, tamaños, perfiles, reducción de cambios pequeños y almacenamiento de diagnóstico de pérdida de contexto. La marca es local en el navegador; nunca sale del dispositivo. Tras un posible corte muestra un aviso discreto al volver a cargar. No afirma que haya ocurrido un Jetsam: para confirmarlo hacen falta registros del iPhone.

## Al integrar
Sin cambios de gameplay, PC, sprites ni combate. El modo 1080 se mantiene como enlace para comparar en el móvil.
