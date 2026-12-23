# Impulsos en la dirección del jugador

## Qué cambia y por qué
La plataforma impulsa hacia el rumbo del joystick o las teclas al pisarla. Si se suelta la entrada conserva la inercia; en reposo salta verticalmente. Se puede dirigir el vuelo. La marca es simétrica, sin flecha hacia una calle concreta.

## Dónde está
`noche/arcade/impulsos.gd`, `noche/arcade/impulso.gdshader`, `noche/partida.gd`.

## Cómo comprobarlo
`tools/prueba_impulsos_arcade.gd`: probar direcciones opuestas, diagonales, giros de cámara, reposo, inercia, vuelo y bloqueo de accesos.

## Al integrar
Solo afecta al Arcade. Las barreras conservan la colisión del mapa incluso durante el impulso.
