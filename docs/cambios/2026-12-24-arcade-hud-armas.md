# HUD y encuadre de armas ilustradas
## Qué cambia y por qué
El rojo/blanco de cómic no combinaba con metal, cuero, madera y armas pintadas. Se sustituye por placas de metal oscuro, latón envejecido y números claros; se conservan el retrato animado original y las posiciones táctiles. La franja inferior de PC ahora ocupa exactamente el espacio reservado (antes se dibujaba al 28,4% a pesar de reservar sólo 15%). La lista lateral se convierte en indicadores pequeños. Cada arma tiene escala estable en todas las poses, ajuste vertical propio, y antebrazos anclados debajo del HUD.
## Dónde está
`noche/arcade/hud_comic.gd`, `hud.gd` y `vista_brutal.gd`. Sin cambios de control, balance, mecánicas ni arte original de referencia.
## Cómo comprobarlo
Pruebas de retrato, FPP HD, sierra y vertical; verificar HUD en escritorio, 19.5:9 vertical/horizontal, y cambio de arma. Comprobar que la interfaz no invada la región de las manos.
## Al integrar
Sólo Arcade. APK beta 1 existente conserva el HUD de su fecha de compilación; la versión web puede avanzar independientemente hasta una beta Android revisada.

## Segunda referencia visual
Se integra la chapa ilustrada enviada por Sebastián mediante regiones exactas de la imagen, sin reutilizar los números, llaves o texto estáticos. Indicadores dinámicos de siete segmentos para salud, armadura y munición; conserva retrato y texto seleccionable del arma. Formato compacto en ambos sentidos, zonas táctiles intactas.

## Composición por arma y recargas a un lado
Referencias técnicas: [dibujo de PSprites de DOOM](https://github.com/chocolate-doom/chocolate-doom/blob/master/src/doom/r_things.c), [documentación PSprite de GZDoom](https://github.com/zdoom-docs/stable/blob/master/api/weapon/PSprite.md), [correcciones panorámicas comunitarias](https://github.com/bangstk/doom-wad-autoloads). Se aprovechan los principios de capas visuales, offsets y encuadres con proporción intacta; no se copian sprites ajenos. Cada grupo tiene tamaño para vertical/horizontal y apoyo lateral propio. Las recargas se desplazan suavemente a un lado, bajan y ajustan ligeramente la escala para mantener los cuadros anchos sin cortes. Se preservan la animación, puntería, cámara, daño y duración real del juego.
