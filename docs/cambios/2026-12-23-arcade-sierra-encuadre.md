# Motosierra más grande e inclinada sin borde recortado

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
El antebrazo del dibujo original termina en una línea vertical visible junto al HUD. Para ocultarla se inclina la representación de la motosierra propia 37 grados hacia la izquierda, se amplía uniformemente un 45 % y se desplaza el ancla hacia la derecha y hacia abajo. Así la empuñadura y el antebrazo nacen visualmente desde el borde inferior, sin deformar las proporciones. La retícula se dibuja como antes y permanece legible.

El polígono texturizado se recorta geométricamente al límite del HUD y del viewport, con UV interpoladas, sin superponer el arma sobre la barra inferior. El encuadre se aplica a los ocho sprites existentes y conserva la selección de fotogramas, balanceo y cambio de arma. No se crean texturas adicionales ni se altera la miniatura original del arsenal. Las otras armas (incluido el respaldo libre) no pasan por esta transformación.

## Dónde está
`noche/arcade/vista_brutal.gd`: exclusivamente el render 2D del grupo propio `sierra`. No se modifica la simulación ni el arte original.

## Cómo comprobarlo
`godot --headless --path . --script tools/prueba_arcade_sierra_encuadre.gd -- --arcade --tactil --solo` verifica entrar en Arcade, adquirir y equipar la motosierra desde los controles táctiles, activar FUEGO, conservar las seis fases de ataque y límites de recorte/UV de las ocho poses en ambas orientaciones. Godot 4.7.2: cero fallos headless y también Metal Forward Mobile en Mac M3.

Capturas reales anteriores y posteriores en `/tmp/arcade-sierra-{antes,despues}-{horizontal,vertical}-{reposo,ataque}.png`. QA de todas las poses originales y transformadas: `/tmp/andujar-sierra-encuadre-qa.png`. El corte del antebrazo desaparece en las cuatro capturas posteriores y la cruceta se mantiene legible. No es una medición de FPS ni una prueba física del navegador móvil.

## Al integrar
Sólo el encuadre visual y su prueba. No copiar los cambios de metadatos de importación generados en el worktree temporal; no requiere ninguna textura nueva ni altera Historia.
