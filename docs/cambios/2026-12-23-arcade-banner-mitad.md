# Banner de una línea, a media altura
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita reducir la barra superior a la mitad. La información principal se dispone en una sola línea: créditos y zona, nivel y progreso de experiencia con arma siguiente, oleadas y restantes, puntuación/racha, tiempo/FPS. La altura pasa de 53–66 a 26,5–33 unidades en horizontal, exactamente la mitad. Molduras más estrechas conservan madera, hierro, remaches y latón. Los poderes, si están activos, disponen de una franja adicional de 16 unidades. El tamaño de letra se ajusta al ancho.

## Dónde está
`noche/arcade/hud_romero.gd`.

## Cómo comprobarlo
Abrir Jugar.command y observar el marco superior. Captura visual Metal 1280×720. El retrato y el marco inferior permanecen intactos.

## Al integrar
Solo interfaz Arcade; sin cambio de simulación, resolución ni efectos.
