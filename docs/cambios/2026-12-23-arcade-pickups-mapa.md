# Arsenal físico arcade

## Qué cambia y por qué
Se empieza exclusivamente con la pistola de reserva infinita. Las nueve armas restantes están colocadas en puntos fijos alcanzables de la ciudad: la escopeta aproximadamente a diez metros del inicio, armas de mayor alcance y capacidad al explorar zonas posteriores y BFG cerca de Plaza de España. Al pasar junto al objeto se recoge automáticamente, se aporta su carga inicial y se selecciona. Nunca se añade un arma por experiencia o nivel.

Hay 18 cajas de munición de familias distintas, cinco botiquines (+25 vida) y una medalla de blindaje (+25), con reposiciones de 48–80 segundos. Acumulan reserva sólo hasta los topes actuales. Las armas se recogen una sola vez por partida. Se conservan las cajas que sueltan enemigos. El paso a San Miguel mantiene al jugador, equipo y munición, sustituye todos los pickups de ciudad por 8 suministros del interior. Reiniciar restaura el mapa.

## Dónde está

Dos MultiMesh acotados (9 armas y 24 suministros), sin físicas independentes ni luces. Las siluetas de pickups son arte pixelado original de juego, reproducible con tools/dibujar_pickups_arcade.py; munición y salud usan atlas propio existente.

## Cómo comprobarlo

Prueba: Godot --headless --path . --script res://tools/prueba_arcade_pickups.gd -- --centro --arcade --solo. Verifica inicio real, colocación navegable, recogida por cercanía y visibilidad, autoequipo, límite, reposiciones, conservación del equipo dentro de iglesia y reinicio.

## Al integrar

Sólo Arcade. No se modifican las armas de Historia. Los objetos son originales del proyecto y se conservan las reservas al entrar en San Miguel.
