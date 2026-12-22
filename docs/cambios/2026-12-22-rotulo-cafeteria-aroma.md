# Rótulo de la cafetería Aroma
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se sustituye solo el rótulo genérico de la fachada identificada por EL BUEN AROMA por el diseño proporcionado por Sebastián, cuyo texto visible es EL DULCE AROMA / CAFETERÍA. Se conserva el identificador original del marcador, la posición y los demás rótulos del mapa.

## Dónde está

La foto original se conserva como textura en noche/atrezzo/Calle/RotuloDulceAroma.jpg. El shader noche/rotulo_cafe.gdshader usa las coordenadas del marco para no mostrar el margen blanco. noche/arquitectura.gd instancia una malla de 4.8 × 1.51 m en la orientación de la fachada y aplica la iluminación nocturna. No se altera la escena centro.tscn.

## Cómo comprobarlo

Prueba: tools/prueba_rotulo_cafe.gd, Godot 4.7.2, headless y gráfico Metal Forward+: exactamente un rótulo, textura y proporciones correctas. Inspección real desde dos ángulos. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
