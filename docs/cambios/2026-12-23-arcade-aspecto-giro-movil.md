# Estabilidad del aspecto durante cambios de orientación en móvil

## Qué cambia y por qué
El lienzo se mantenía con dimensiones CSS en píxeles calculadas en el primer resize, lo que podía dejar un tamaño anterior si Safari notificaba el giro antes de terminar el cambio de viewport y safe-area. Ahora el CSS permanece relativo al contenedor. ResizeObserver detecta la geometría real final y la comprobación se repite de forma acotada al girar, volver del historial o restaurar la página. Los cambios de aspecto fuerzan el tamaño correcto del búfer aunque sean pequeños, mientras se siguen evitando realocaciones por reajustes proporcionales insignificantes. No se reinicia la simulación.

## Dónde está
`tools/arcade_web/arranque.js`, `tools/arcade_web/prueba_carga.mjs`, `tools/prueba_arcade_vertical.gd`. Se mantienen la resolución 900p predeterminada, los perfiles de calidad y los controles en ambas orientaciones.

## Cómo comprobarlo
Las pruebas JS reproducen seis cambios de orientación con safe-area tardía sin otro evento window.resize, cambios asimétricos pequeños y geometría transitoria 0×0. La prueba Godot ejecuta múltiples giros y verifica el aspecto real del HUD y cámara, continuidad de la partida y toques. Ejecutar Node tras exportar, y Godot con `--script tools/prueba_arcade_vertical.gd -- --tactil`.

## Al integrar
Publicar nuevo arranque junto a su hash en version.json. No se cambia el motor ni la simulación. La prueba gráfica nativa verifica el aspecto contra el tamaño efectivo de la ventana tras los límites del escritorio. Validación final en Safari/iPhone físico pendiente.
