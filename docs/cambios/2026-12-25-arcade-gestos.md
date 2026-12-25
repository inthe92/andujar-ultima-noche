# Los demonios pesan al andar, se lanzan al atacar y no cambian de tamaño

## Qué cambia y por qué

- **Tamaño.** Las poses de ataque y dolor del Mayordomo del Caos están dibujadas al 76 % de la escala de marcha: encogía cada vez que atacaba o recibía un golpe. Ahora se dibujan a su tamaño, sin tocar los PNG. Los otros quince se han comparado a la vista y no tienen un desajuste parecido.
- **Marcha de un solo dibujo.** Diez demonios se deslizaban con un balanceo de 3,5 cm como mucho. Ahora suben y bajan entre 6 y 10 cm y cargan el peso a cada lado, al ritmo de los metros que recorren. La cantora flota.
- **Ataque.** El cuerpo se echa atrás 10 cm al preparar. Quien golpea avanza 26 cm; quien dispara acusa el retroceso.
- **Transiciones.** Cada gesto entra y sale poco a poco, aunque el cambio de pose sea seco.

Solo se desplaza el dibujo. Posición, choques, puntería y daño no cambian. No hay fotogramas inventados ni fundidos, que emborronarían el píxel.

## Dónde está

`noche/arcade/demonios.gd`: `ESCALA_POSE`, `gesto` y las constantes `PASO_ALTO`, `PASO_LADO`, `RECULA`, `EMBISTE` y `RETROCESO`.

## Cómo comprobarlo

1. `godot --headless --path . --script res://tools/prueba_arcade_gestos.gd` recorre los 16 demonios andando, heridos y atacando. Debe terminar en `0 fallos`, con saltos menores de 6 cm por fotograma.
2. En pantalla: Mayordomo desde la ola 9, nazareno y tamborilero desde la 4 y la 5.
3. Pendiente de arte: ciclos de marcha de los diez demonios de un solo dibujo y pose de dolor de nazareno y tamborilero.

## Al integrar

Si llega una lámina nueva del Mayordomo a la escala correcta, quita su línea de `ESCALA_POSE`. Al añadir un ciclo de marcha, el balanceo se apaga solo; dale su `ZANCADA`.
