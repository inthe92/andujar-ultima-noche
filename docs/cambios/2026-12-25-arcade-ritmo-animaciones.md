# Ritmo de las animaciones de combate y marcha

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (7e33722)

## Qué cambia y por qué

Destellos FPP breves, recuperación con las poses originales y cadencia intacta; la motosierra enlaza sus seis poses de corte sin reiniciar en cada tick de daño y termina al soltar. La ballesta reduce la duración del destello. Las muertes empiezan con mayor rapidez y se asientan al final, manteniendo duración total y todas las poses dibujadas. El aviso de ataque de un jefe permanece visible cuando recibe daño, porque su carga ya no se interrumpe en la simulación. Los enemigos terrestres con una sola pose de marcha tienen un balanceo visual mínimo, vinculado a la distancia recorrida, no a un reloj arbitrario. No es una animación de piernas ni añade sprites falsos.

## Dónde está

`noche/armas.gd` (sólo reloj visual Arcade), `noche/arcade/vista_brutal.gd`, `noche/arcade/demonios.gd`, `tools/prueba_arcade_ritmo_animacion.gd` y `tools/equipo.py`.

## Cómo comprobarlo

Godot 4.8 headless: 41 comprobaciones propias de ritmo, destellos, las seis poses de motosierra, muertes y aviso de jefes, 0 fallos. Regresión de 9 suites (cadencia, FPP HD, pistola vídeo, ballesta, demonios, muertes, jefes direccionales, cofrade de la maza y HUD armas), todas con 0 fallos. Comparativa de sprites renderizada a partir de las secuencias de selección real antes/después, sin mapa ni audio. Verificación gráfica dentro del motor 4.7.2 y pantalla física, pendientes antes de publicar.

Revalidado en el Mac con Godot 4.7.2: las mismas pruebas y regresiones, 19 suites sin fallos en total; aún pendiente la verificación visual en un dispositivo real y las hojas nuevas.

## Al integrar

Conservar las correcciones anteriores de guardado y congelación del remate. Este cambio no añade armas, enemigos, animaciones generadas ni afecta a la campaña. Diez de 16 criaturas aún tienen una sola pose de marcha: cofrade de la maza, nazareno, tamborilero, portador, cantora, borracha, mayordomo, Virgen, herrero y puntero. Hace falta pedir hojas de marcha de cuatro poses reales para ocho direcciones, con pivote de pies e identidad coherentes; las voladoras requieren aleteo, no pasos. Faltan también las poses específicas de machete. No publicar como nueva marcha completa hasta revisar las hojas y verlas en el motor.
