# Transparencia corregida de fogonazos y humo propios

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Los fogonazos de las hojas JPEG incluían blancos de iluminación real que el primer recorte interpretaba como fondo: aparecían pequeños agujeros oscuros al disparar. El extractor conserva ahora los componentes luminosos encerrados cerca del destello auténtico, excluyendo siempre los componentes conectados al borde exterior de la celda. La protección del núcleo de pistola se amplía. En los fotogramas de motosierra, la voluta azul/gris derecha se desvanece dentro de los últimos 13 píxeles lógicos para evitar el corte duro de la cuadrícula, sin suavizar la carcasa ni las manos.

## Dónde está
`tools/importar_armas_propias.py` y los PNG afectados de `armas/{pistola,escopeta,fusil,sierra}`. Se mantienen los rectángulos previamente instalados y la lona lógica 320×168 en los 34 fotogramas, sin alterar nombres, offsets ni estados del manifiesto.

## Cómo comprobarlo
Volver a generar con `python3 tools/importar_armas_propias.py`. Comparar visualmente los fogonazos y el humo sobre el fondo oscuro de `/tmp/arma-pistola-escopeta-fusil-sierra-qa.png` y `/tmp/arma-pistola-qa.png`. Los agujeros de iluminación han desaparecido en la inspección de la escopeta y el fusil; la pistola conserva el núcleo luminoso, la sierra el humo gradual. Dimensiones y offsets se comprobaron contra los 34 PNG originales instalados.

## Al integrar
Corrección gráfica localizada; ningún cambio de mecánicas, sonido, posición ni escala de las armas, ni del juego de terror original.
