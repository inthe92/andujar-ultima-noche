# Toldo corrido y rótulo inferior de la cafetería
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Por indicación de Sebastián, los paños rojos de una misma fachada de café se unen sin huecos interiores, mantienen los márgenes de muro de los extremos y no duplican laterales en las uniones. Los soportes interiores se trasladan hacia el centro de cada paño para no cruzar el rótulo. El cartel El Dulce Aroma vuelve junto a la fachada, debajo de la lona; ancho 4,2 m conservando la proporción original. No se toca el identificador de mapa ni se recolocan puertas o mobiliario.

## Dónde está

Archivos: noche/toldos.gd y noche/arquitectura.gd.

## Cómo comprobarlo

Godot 4.7.2: 21 lotes, 7.806 triángulos, altura de lona libre mínima 2.074 m, 0 fallos headless. Prueba del rótulo headless y gráfico Metal/Forward+ desde dos ángulos: una malla, altura del centro 2.852 m y tamaño correcto, sin brazos cruzados ni interrupción del faldón. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.
