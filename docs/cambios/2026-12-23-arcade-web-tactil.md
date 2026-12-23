# Arcade · arranque web para pantalla táctil

**Rama:** `arcade/ultima-resaca`.

## Qué cambia y por qué
El lanzador identifica pantalla táctil o puntero grueso al iniciar. Mantiene el aviso y el mapa nativos, activa el mismo control táctil con `--tactil` y evita solicitar bloqueo del puntero en móvil. El navegador conserva el zoom desactivado sólo durante la aplicación. La pantalla inicial aconseja horizontal; ya dentro de la partida, el control táctil pausa en vertical y pide girar el móvil.

El lienzo usa la zona segura real del navegador (notch, bordes y barras), manteniendo el límite de resolución 540×1152 según orientación. Al girar o regresar desde el historial, recalcula el búfer sin reiniciar la descarga. El escritorio continúa con redimensionado normal de Godot. Se escuchan cambios de la ventana y del viewport visual.

## Dónde está
`tools/arcade_web/{index.html,arranque.js,exportar.py,prueba_carga.mjs}` y `noche/portada/inicio.gd`; `--tactil` por sí solo conserva la ruta de carga directa al centro y la entrada del modo Arcade.

## Cómo comprobarlo
Los tests de carga conservan el hash y los reintentos, y comprueban las dimensiones al girar y las zonas seguras. Para una pantalla horizontal lógica 852×393 con 45 px libres a cada lado, se obtiene un lienzo CSS de 762×393 y un búfer de 1047×540, sin que los controles ocupen el notch. La prueba de controles de Godot cubre la interacción táctil independiente.

## Al integrar
Sin bibliotecas ni peticiones externas añadidas. No se modifican los controles de escritorio ni los datos del juego de terror original. Los controles en iPhone físico quedan sujetos a una partida real de prueba; las pruebas automatizadas no son un benchmark de rendimiento en móvil.
