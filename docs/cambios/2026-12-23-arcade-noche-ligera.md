# Noche más oscura sin efectos adicionales

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
La luz general de Arcade parecía demasiado diurna. Se reduce el brillo del ajuste ya existente del Environment de 1,04 a 0,78, la energía ambiental de 0,31 a 0,24 y se aplica un contraste moderado de 1,18 (antes 1,14). Se conservan las ventanas, hogueras y farolas visibles, así como la legibilidad del HUD. No se crean luces, sombras, niebla, bloom ni pasadas de postprocesado adicionales; la corrección está integrada en el mismo ajuste de color. La escala de resolución y los presupuestos de efectos siguen iguales.

## Dónde está
`noche/ambiente/atmosfera.tres` y `tools/prueba_arcade_rendimiento.gd`.

## Cómo comprobarlo
Abrir Jugar.command y recorrer Ollerías y la Plaza de España. Comparación de capturas a 1280×720 en Godot 4.7.2 Metal, con opciones de brillo 0,84 y 0,76, de las que se eligió el punto intermedio 0,78 para que las calles se lean durante el combate. Captura final con ocho especies de demonios en Plaza de España y prueba gráfica con cero fallos. Las doce pruebas de Arcade pasaron, incluida la verificación del presupuesto de rendimiento. No se afirma una cifra de FPS sostenidos en Steam Deck.

## Al integrar
Solo en la rama Arcade. No cambia la iluminación del proyecto de terror original, ni sus opciones, ni sus partidas guardadas.
