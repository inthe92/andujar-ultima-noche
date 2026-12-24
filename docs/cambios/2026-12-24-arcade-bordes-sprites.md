# Bordes más limpios en Arcade
## Qué cambia y por qué
Filtro localizado de mate claro: sólo píxeles poco saturados y claros en contacto con transparencia consultan su vecindad; mezcla el color interior y reduce la opacidad. Se conserva la muestra nearest, dimensiones, transparencia del resto, animaciones, puntos de apoyo y PNG originales. No se toca la interfaz gráfica ni el modo Historia.
## Dónde está
`borde_sprite.gdshaderinc` común a enemigos/cadáveres, atlas de objetos/armas de suelo y arbolado; las armas en primera persona se dibujan en una capa bajo el HUD con `borde_canvas.gdshader`. Sin luces, posproceso de pantalla completa, nuevas imágenes ni geometría adicional. El efecto se puede desactivar con intensidad 0 para comparar.
## Cómo comprobarlo
`tools/prueba_arcade_bordes.gd` compara el render real en Plaza de España con el filtro apagado y encendido; comprueba material, textura y que el arma se oculta en pausa. Ver también las pruebas de orientación, HD, muertes, arbolado y objetos.
## Al integrar
Sólo rama Arcade. Mantener el pixel art y el contraste de los blancos deliberados. El coste real en iPhone sigue por medir.
