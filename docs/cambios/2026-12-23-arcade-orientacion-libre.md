# Arcade móvil: jugar en vertical y horizontal

## Qué cambia y por qué
Eliminar el bloqueo de la orientación vertical. Jugar en cualquier posición y poder girar el teléfono en mitad de la misma partida sin pausarla, reiniciarla ni perder inventario.


- HUD vertical en dos filas superiores y dos inferiores. Arma y munición tienen zonas táctiles amplias; joystick y fuego en las esquinas inferiores y salto encima del fuego.
- La cámara vertical amplía el FOV a 104 grados, manteniendo retícula y disparo alineados. El sprite de arma ocupa un poco menos y permanece centrado. El HUD, cámara y arma horizontales conservan el diseño existente.
- Pausa, aviso inicial, derrota y victoria se dibujan en ambos formatos. Los botones de victoria se apilan en vertical.
- Al redimensionarse la ventana, se liberan los IDs, salto y disparo pendientes sin bloquear la simulación. El lienzo del navegador conserva su relación de aspecto y las áreas seguras del dispositivo, sin imponer orientación.

## Dónde está

`noche/tactil.gd`, `noche/arena.gd`, `noche/noche.gd`, el HUD y el render del arma de Arcade, la entrada web.

## Cómo comprobarlo
`Godot --headless --path . --script res://tools/prueba_arcade_vertical.gd -- --tactil`: 19 comprobaciones sin fallos (argumento exacto de lanzamiento web). Repetida con Metal, sin fallos y capturas reales 486×1053 y 1053×486 de partida, aviso, pausa y finales. Regresión `prueba_arcade_tactil.gd -- --centro --arcade --tactil --solo`: 40 comprobaciones sin fallos. Se comprueba movimiento, disparo, rotación, cambio de arma, reinicio y continuidad de simulación. No se altera campaña ni PC/mando.

## Al integrar
Eventos de pantalla y redimensionado se simularon sobre escena real de Godot. Falta prueba física iPhone/Android y Safari tras despliegue. No se añade resolución gráfica ni objetos.
