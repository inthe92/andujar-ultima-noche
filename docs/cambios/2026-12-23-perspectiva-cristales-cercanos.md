# Perspectiva estable al acercarse a los cristales

**Rama** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

La prueba visual con cámara a 38 cm del escaparate reproducía juntas curvas y muebles estirados. El determinante de las derivadas UV normalizadas podía quedar bajo 1e-8: el límite anterior reducía la escala de la estancia de manera variable por píxel. Ahora se reconstruye la métrica del paño en texeles, se calcula el origen antes de limitar las coordenadas del rayo, y se aplica un retroceso suave de cámara virtual a muy corta distancia para suavizar el paralaje. Las tiendas y cafeterías tienen margen lateral, suelo bajo el alféizar y altura mínima de 2,65 m: el vidrio es una abertura, no toda la habitación. Se mantienen los marcos, reflejos, mobiliario virtual y control de profundidad.

## Dónde está

- `noche/fachada.gdshader`
- `tools/prueba_profundidad_urbana.gd`
- `docs/memoria/tareas/interiores-escaparates.md`

## Cómo comprobarlo

Godot 4.7.2, Forward+ Metal: 12 encuadres reproducidos antes y después, comercio y cafetería a 2,7, 1 y 0,38 m, frontal y oblicuo. Las juntas de suelo y muebles dejan de curvarse; se conserva el paralaje. Catálogo 132 IDs, 0 fallos. No hay prueba física en Steam Deck.

## Al integrar

Sólo shader, cobertura de regresión y documentación. Sin mallas, luces, colisiones ni cambios de mapa. La sincronización remota inicial no pudo realizarse por DNS; referencia local conocida 7f2bce8. Pendiente de publicación.
