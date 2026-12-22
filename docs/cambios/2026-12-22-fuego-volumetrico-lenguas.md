# Revisión de las llamas volumétricas
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Tras revisar el tráiler, se sustituye el campo de densidad cónico de la hoguera por tres lenguas volumétricas de alturas y fases distintas. La advección del ruido y la deformación horizontal producen pliegues ascendentes y huecos. El núcleo tiene menos intensidad, más contraste con los bordes rojizos y el humo frío ocupa la parte superior. La esfera de partículas alternativa se conserva. El volumen usa 20 pasos (antes 16), con el mismo límite de 45 m.

## Dónde está

Archivos: noche/objetos/hoguera_viva.gdshader y noche/objetos/Hoguera.tscn. No se cambian posiciones de hogueras, mapa, niebla, luz de fachadas ni disparadores de Historia.

## Cómo comprobarlo

Pruebas: prueba_hoguera_viva.gd en Godot 4.7.2, 36 objetos, OK en headless y dos pruebas gráficas Metal/Forward+. Grabación nativa final de seis segundos, 960 × 540, 24 FPS; se revisó un fotograma intermedio y se verificó la codificación MP4 de seis segundos con audio. Pendiente valoración visual de Sebastián y rendimiento en Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
