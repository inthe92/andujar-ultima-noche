# Controles táctiles y HUD móvil de Andújar Arcade

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Se adapta Arcade al juego horizontal con varios dedos en iPhone, Android y navegador móvil. Se detecta dispositivo táctil y se activa también con el primer evento de pantalla táctil o el flag de prueba `--tactil`. Se mantiene el lienzo horizontal con proporción real de la pantalla; si el usuario gira en vertical, la partida espera a que vuelva a horizontal.

- Joystick analógico flotante a la izquierda; su base visual evita el margen lateral y el HUD inferior. Recorrido máximo para esprintar.
- Arrastrar la parte derecha mueve la cámara; FUEGO se mantiene pulsado y puede apuntar si no hay otro dedo dedicado a cámara.
- SALTO, RECARGA, CAMBIAR y USAR/ABRIR reciben pulsaciones independientes. Los suministros físicos siguen recogiéndose por proximidad; ABRIR compra el acceso si cumple las oleadas y créditos.
- ACCIONES abre controles secundarios (patada, petardo, linterna, dual, escudo, esquivas, alternar apuntado y agachado) y un selector directo de armas desbloqueadas. Los elementos adicionales no invaden permanentemente la vista.
- Se puede elegir una carta tocándola, pausar, ajustar sensibilidad, reanudar, reiniciar al perder o continuar en infinito al superar la ola 20, sin teclado.
- Cada dedo conserva su función por identificador. Se libera por separado, incluso si hay cancelación; pausar, pérdida de foco y cambio de tamaño limpian los estados. Se descarta el ratón emulado del mismo toque.

El HUD móvil conserva la estética del marco original pero reduce las estadísticas a dos filas compactas, márgenes laterales en relaciones 19.5:9 y 20:9, botones grandes translúcidos y el centro de pantalla libre. No añade luces, texturas, postprocesado ni cambios de resolución de render. Los controles y HUD de teclado/ratón/mando mantienen sus rutas normales.

## Dónde está

- `noche/tactil.gd`: layout, joystick, IDs, menús y cancelación.
- `noche/arena.gd`, `noche/noche.gd`: entrada real del juego, avance, foco y elección de armas/mejoras.
- `noche/arcade/hud.gd`: interfaz landscape y menús.
- `tools/prueba_arcade_tactil.gd`: secuencia de prueba con eventos táctiles.
- En web, el lanzador gestiona detección, lienzo responsive y el aviso de giro.

## Cómo comprobarlo

```sh
Godot --headless --path . --script res://tools/prueba_arcade_tactil.gd -- --centro --arcade --tactil --solo
```

Godot 4.7.2 con el mapa real: 32 comprobaciones de joystick proporcional, cámara alternada, tres dedos simultáneos, movimiento/disparos efectivos, cancelación, ratón duplicado, salto, recarga, cambio y selector de armas, acciones, elección de XP, compra real de accesos, pérdida de foco, victoria/infinito, reinicio y giro de pantalla, cero fallos. La prueba gráfica Metal verifica el HUD real a resolución panorámica; las pruebas físicas con Safari/Chrome y dedos de un usuario siguen siendo necesarias. La prueba de oleadas con controles de escritorio también pasó.

## Al integrar

Sólo Arcade. No se toca el proyecto original Mountains, los recursos de licencia ni la simulación de combate. Mantener `pointing/emulate_mouse_from_touch=false` y la política de lienzo sin desplazamiento del navegador.
