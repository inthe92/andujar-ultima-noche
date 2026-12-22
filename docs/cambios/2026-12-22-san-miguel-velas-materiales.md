# San Miguel: acabado nocturno a la luz de las velas
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué
A partir de la nueva foto de iluminación del interior, se reduce la luz ambiental y se separa el azul apagado de los ventanales del ámbar de las velas. Dos filas de 21 velas reales a ras de suelo recorren la nave. La geometría de las llamas se agrupa en una sola malla animada; la cera emite una luz tenue y doce luces nativas cercanas iluminan mobiliario y suelo con parpadeo suave. Ocho focos cálidos bañan los pilares desde abajo. La piedra pulida tiene reflejos analíticos dependientes de la vista, sobre la base de las posiciones de las 42 velas, no SSR ni 42 luces adicionales. La alfombra queda restringida al presbiterio.

El material del interior incorpora muestras del atlas original del Centro, cal con pátina y humedad localizada, piedra con juntas y variación por sillar, veta del roble y pátina del dorado, y losas de piedra con rugosidad modulada. No se alteran la planta, capillas, colisiones ni el recorrido previo.

## Dónde está
`noche/iglesia/SanMiguel.tscn`, `material_iglesia.gdshader`, `llama_vela.gdshader`, `visita_san_miguel.gd`; regeneración `tools/modelar_san_miguel.gd`. Grupos editables VelasDelPasillo e IluminacionDePilares. Verificación de cantidades y geometría en `tools/prueba_san_miguel.gd`.

## Cómo comprobarlo
Godot 4.7.2 Metal/Forward+: render real de la nave y retablo, con llamas, reflejo en solería y contraste ambiental revisados. Headless final: 42 llamas agrupadas, 12 luces de vela, 8 baños de piedra, recorrido por nave/laterales, capillas, sacristía y vuelta a plaza; 0 fallos. Sin medición en Steam Deck; la escena en modo Visita permanece independiente de Historia. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
