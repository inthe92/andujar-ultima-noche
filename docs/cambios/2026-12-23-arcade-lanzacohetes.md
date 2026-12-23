# Séptima arma propia: lanzacohetes de Arcade

## Qué cambia y por qué
El lanzacohetes ficticio es la séptima arma del Arsenal, un pickup único y alejado del comienzo de Ollerías. Se recoge automáticamente al pasar, arma equipada con una carga y una de reserva. La reserva máxima es tres; dos cajas propias de un solo uso se encuentran en la ciudad, una en San Miguel y los jefes élite pueden dar otra ocasionalmente si se posee el arma. Las bajas normales no generan cohetes, ni el favorecimiento temporal de Caos crea disparos gratuitos de esta arma. El objetivo es que cada uso sea un premio escaso de Arcade.

Al disparar aparece una esfera luminosa de videojuego; la simulación del mapa comprueba sus colisiones ficticias y reutiliza el pulso circular de Resaca, con reacción, puntuación, ignición de naranjos y bajas existentes. Máximo cuatro instancias en un solo MultiMesh, sin cuerpos físicos, luces, partículas nuevas, balística ni seguimiento. Al cambiar al interior se limpia el efecto exterior, se conserva arsenal y reserva.

## Dónde está
`noche/armas.gd` (ID 11, activo sólo en Arcade), `noche/arcade/cohetes.gd` (pool visual y efecto), `noche/partida.gd`, `noche/arcade/director.gd`, `noche/arcade/botin_municion.gd` y `pickups.gd`. Tecla 7 y ciclo táctil de ARMA, HUD con carga/reserva y caja tipo 2. El recorte técnico propio de la hoja de Sebastián sustituye celda 4 libre del atlas de armas; la edición visual de primera persona y caja se incorpora en la tarea de arte. No se incluyen hojas JPEG originales.

## Cómo comprobarlo
`godot --headless --path . --script res://tools/prueba_arcade_lanzacohetes.gd -- --centro --arcade --solo` — 21 comprobaciones sin fallos: recogida, inventario, selección, cajas y reserva, pulso en la escena jugable, colisión ficticia de fachada, recarga limitada, Caos, pool, iglesia y reinicio. Regresión de pickups, munición, desbrozadora y arsenal: cero fallos. Alta en `tools/equipo.py`, exportación web requiere el manifiesto propio `lanzacohetes`.

## Al integrar
Combinar con el commit de arte antes de exportar. No se modifican animaciones existentes, secretos, economía, XP, menús ni ritmo. No se ha medido el equilibrio en una partida humana ni probado móvil físico; la prueba de integración visual se realiza una vez presentes los sprites. La mecánica es exclusivamente de juego ficticio.
