# Arcade táctil: controles naturales

**Rama:** `arcade/ultima-resaca`.

## Qué cambia y por qué
Se reduce la interfaz móvil a joystick, cámara libre, disparo sostenido, salto y pausa. Sin panel de acciones ni botones duplicados. Algunos accesos requieren créditos: ABRIR solo aparece al acercarse a una barricada; nunca activa escudo.

En la barra inferior, toca ARMA para elegir entre las armas desbloqueadas y MUNICIÓN para recargar. Si el cargador se agota, se solicita una recarga automática con las reglas de reserva, duración y animación existentes. El selector limpia la pulsación activa y bloquea toques fuera de su panel.

## Dónde está
`noche/tactil.gd`, `noche/arena.gd` y `noche/arcade/hud.gd`.

## Cómo comprobarlo
`godot --headless --path . --script res://tools/prueba_arcade_tactil.gd -- --centro --arcade --tactil --solo` y la misma con render para capturar landscape real y arsenal. 34 comprobaciones headless sin fallos, validación gráfica Metal satisfactoria y test de acciones de PC correcto.

## Al integrar
Se conservan las entradas de teclado y mando, las mecánicas de PC y la campaña original. Sin recursos nuevos, sin cambios de mapa ni de economía.
