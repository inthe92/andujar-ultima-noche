# Cinco armas propias en el Arcade

## Qué cambia y por qué
Se quedan pistola, escopeta, motosierra, fusil y doble escopeta, los cinco conjuntos de sprites propios. El resto y las variantes duales con arte de respaldo dejan de estar disponibles en Arcade. Cuatro armas esperan en la ciudad, con pistola inicial, y se mantienen 24 suministros; sólo aparecen cartuchos y balas.

## Dónde está
`noche/armas.gd`, `noche/arena.gd`, `noche/partida.gd`, `noche/arcade/pickups.gd`, `botin_municion.gd`, HUD.

## Cómo comprobarlo
`tools/prueba_arcade_arsenal.gd`, `tools/prueba_arcade_pickups.gd`, `tools/prueba_arcade_municion.gd`. Las teclas 1–5 corresponden a los cinco conjuntos, el selector móvil los cicla, las armas retiradas no aparecen ni se pueden equipar. La iglesia conserva el equipo y las reservas.

## Al integrar
Se conservan los identificadores internos y los archivos de respaldo para posible uso futuro. No se toca Historia ni se cambian los cinco sprites aprobados.
