# Apuntado fino opcional por giroscopio

## Qué cambia y por qué
Apuntar sin perder el control táctil: mover físicamente iPhone/Android para pequeños ajustes, arrastrar para giros amplios, joystick y fuego simultáneos. Desactivado inicialmente.


Botón Activar giroscopio antes de JUGAR en navegador móvil seguro y durante pausa. Al tocarlo se solicita permiso de orientación si Safari lo exige; denegación o ausencia del sensor no rompe el juego. Se puede desactivar durante pausa. No hay telemetría ni almacenamiento persistente del sensor.

Se convierten los ángulos de orientación relativos en cuaterniones (rotaciones Z-X'-Y'') y deltas incrementales, no una orientación absoluta de cámara. Rotación del sistema de ejes por pantalla vertical y las dos horizontales. Filtro suave, zona muerta, cap y descarte de grandes saltos o muestras atrasadas. Recentrado al girar, perder foco, ocultar o pausar. Sólo activa cámara en juego táctil vivo. El ajuste de inversión vertical se respeta. Sin cambios en combate, cámara de PC ni campaña.

Referencias primarias: [W3C Device Orientation and Motion](https://www.w3.org/TR/orientation-event/), [Godot JavaScriptBridge](https://docs.godotengine.org/en/stable/classes/class_javascriptbridge.html).

## Dónde está

`tools/arcade_web/gyro.js`, `noche/arcade/giroscopio.gd`, `noche/arena.gd` y la entrada web.

## Cómo comprobarlo
`node --test tools/arcade_web/prueba_gyro.mjs`: 6 pruebas de sensor sintético, permiso en clic, denegación, ejes portrait/landscape, reset y cap sin deriva. `godot --headless --path . --script res://tools/prueba_arcade_gyro.gd -- --tactil`: ocho comprobaciones en la escena real (deltas cámara, fuego simultáneo, invertir vertical, pausa, PC y datos inválidos). Integrada en tools/equipo.py.

## Al integrar
La prueba del sensor es sintética; no se ha podido conceder permiso ni medir respuesta de un iPhone o Android físico. El navegador recibe el delta sólo en una exportación web, mientras que la prueba Godot inyecta esos deltas sin depender de un dispositivo. Requiere HTTPS y navegador compatible. La preferencia dura la pestaña actual.
