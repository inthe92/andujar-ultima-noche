# La salida de Juego Pelotas activa la frase de la música

**Fecha** · 2026-12-21 · **Origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La frase se activa una sola vez al salir del callejón por cualquier lado, antes del centro del cruce. Hasta el primer testimonio, ir recto o a la izquierda devuelve el aviso «Debería investigar la calle Ollerías primero». Se puede retroceder.

## Dónde está

`noche/historia.gd` mide 8,5 m desde `InicioJuegoPelotas` sobre el eje local del marcador. `guiar` limita al jugador en el cruce sin tocar la geometría. `noche/partida.gd` aplica el límite y `noche/diario.gd` muestra el aviso. La música mantiene su tiempo de corte.

## Cómo comprobarlo

`tools/prueba_historia.gd` comprueba tres puntos del ancho, la salida andando y los dos desvíos. Las dos rutas de campaña acabaron sin fallos en Godot 4.7.2 sobre macOS M3. Se revisó el texto desde la cámara del jugador.

## Al integrar

Revisar los límites si se gira el marcador o se cambia el cruce. Los desvíos se desbloquean al hablar con Inés. La escena manual del Centro se conserva.
