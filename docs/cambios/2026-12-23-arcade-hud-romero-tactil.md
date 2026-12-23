# Recuperación de la interfaz original en móvil

## Qué cambia y por qué
Recuperar el estilo visual de la interfaz original (romero enmarcado, latón, hierro y madera) que se había simplificado al añadir controles táctiles. Conservar jugabilidad móvil actual y ambas orientaciones.

## Dónde está
La barra inferior horizontal recupera las seis celdas clásicas: munición, salud, retrato central recortado al contorno del arco original, arma, blindaje y bajas. Las placas biseladas, vetado, remaches y los iconos de equipo reutilizan las técnicas y recursos del HUD de escritorio. En vertical la imagen central ocupa las dos filas para dejar a izquierda salud y munición y a derecha blindaje, bajas y arma. Se mantienen los límites de altura (68 horizontal y 102 vertical), safe areas y el marco superior fino.

Tocar toda la celda munición recarga; tocar arma cambia directamente a la siguiente desbloqueada. Las áreas táctiles coinciden exactamente con las molduras visibles. El retrato no intercepta ninguna de estas acciones. No se añade selector, experiencia, menús ni cambios a disparo, sprites de armas, cámara o presupuesto gráfico.

## Cómo comprobarlo
Capturas de la partida real renderizadas con Metal en 486×1053 y 1053×486, comprobadas visualmente. `prueba_arcade_vertical.gd -- --tactil` comprueba además las dos placas táctiles, el retrato no interactivo, giro y continuidad de partida. `prueba_arcade_tactil.gd -- --centro --arcade --tactil --solo` verifica la regresión del control horizontal. Se conserva el HUD PC sin modificación funcional.

## Al integrar
Pruebas con eventos táctiles simulados en Godot real; falta comprobar físicamente en iPhone/Android. No cambia recursos descargados ni la estrategia de caché del navegador.
