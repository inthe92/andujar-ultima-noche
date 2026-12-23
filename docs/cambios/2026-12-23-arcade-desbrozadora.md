# Sexta arma propia: desbrozadora infernal

## Qué cambia y por qué
Añadir una herramienta ficticia de barrido cuerpo a cuerpo independiente de la motosierra, sin sustituir el arsenal ni recuperar menús o experiencia.

## Dónde está
ID 10 propio de Arcade, sexta posición del selector circular y tecla 6. Pickup físico único en un punto alcanzable, separado de las otras cinco armas. Al pasar se recoge automáticamente y queda disponible. El icono del mapa reutiliza la celda 2 libre del atlas 3×3 con recorte del disco, protector y asta de la hoja de Sebastián (sin manos ni fondo).

Ataque de juego ilimitado sin munición: barrido cercano de hasta tres enemigos visibles a 3,2 m, 48 de daño por contacto y cadencia base de 0,32 s. La motosierra mantiene su ataque individual más rápido. Se conserva simulación de colisiones, puntuación, muerte, arsenal, San Miguel y reinicio; campaña intacta. El HUD cuenta seis armas y muestra ∞ en la desbrozadora, con las áreas actuales para cambio directo y recarga. Posición de montaje y animaciones de primera persona se integran por separado con el grupo visual `desbrozadora`.

## Cómo comprobarlo
`Godot --headless --path . --script res://tools/prueba_arcade_desbrozadora.gd -- --centro --arcade --solo`: 18 comprobaciones sin fallos, incluye recogida real, teclado/móvil, daño real en escena, barrido de tres blancos, no gasto, muerte y reinicio. Regresión de pickups y arsenal: cero fallos, 20 olas completadas en simulación ideal de 1200,25 s. Se añade prueba a tools/equipo.py y exportador exige el grupo propio desbrozadora.

## Al integrar
Pruebas de simulación y control de juego, no de equilibrio humano ni dispositivo móvil físico. La animación y arte de primera persona se validan en su integración visual posterior. No se incluyen hojas JPEG originales en repositorio público.
