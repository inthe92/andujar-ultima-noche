# HUD de cómic original
## Qué cambia y por qué
El HUD sigue la referencia del jugador: placas oblicuas de tinta negra, papel crema y rojo, números grandes, brújula, retrato propio, arma activa resaltada y lista lateral en escritorio. Los valores son dinámicos; sin tarjetas de acceso ni armas inexistentes.
## Dónde está
`noche/arcade/hud_comic.gd`, `noche/arcade/hud.gd`, distribución de rectángulos en `noche/tactil.gd`. Se reutilizan las vistas de suelo propias para iconos, sin imágenes nuevas ni otro render 3D.
## Cómo comprobarlo
`tools/prueba_arcade_tactil.gd`, `tools/prueba_arcade_vertical.gd` y `tools/prueba_arcade_paleta.gd` en Godot. Comprobar vida, blindaje, munición, brújula, lista y giro; tocar arma y munición en ambas orientaciones.
## Al integrar
Sólo Arcade. El menú táctil permanece directo, sin selector ni acciones extra. La referencia de imagen no se distribuye; se mantiene el retrato propio.

Se integra también la hoja original de doce expresiones del romero. Retrato transparente de resolución nativa 400×350 por celda, no ampliado. Cambios por vida, daño reciente, disparo, baja, mirada, potenciadores y derrota.

Corrección solicitada: se recortan y usan literalmente las placas, la brújula, las explosiones gráficas y la franja de la imagen entregada, con fondo transparente y valores impresos sustituidos por datos reales. Las tarjetas inexistentes se retiran. Los retratos expresivos propios sustituyen al soldado de ejemplo. En táctil se reubican los recortes para no invadir los controles ni bloquear el cambio directo.
