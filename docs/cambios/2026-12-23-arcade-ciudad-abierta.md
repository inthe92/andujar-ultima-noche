# Ciudad abierta desde la primera oleada

## Qué cambia y por qué
El jugador puede recorrer todas las calles desde el inicio. Se eliminan los portones y restricciones de navegación, el botón de compra y los indicadores de puertas. Las oleadas siguen al jugador, aparecen cerca en calles diferentes y conservan sus límites de enemigos activos. Al concluir la oleada 19 entra directamente a San Miguel, sin paseo obligatorio. Los créditos se conservan como estadística y las mejoras no se alteran.

## Dónde está
`noche/arcade/zonas.gd`, `noche/arcade/director.gd`, los HUD y control táctil de Arcade.

## Cómo comprobarlo
`tools/prueba_arcade_zonas.gd`: rutas y oleadas reales en diez calles y plazas de la ciudad desde la primera ronda. Pruebas de arsenal, iglesia y táctil actualizadas.

## Al integrar
Sin editar el mapa base, ni la rama Historia. Se conservan las colisiones de edificios, coches y demás elementos útiles, y el jefe final dentro de San Miguel.
