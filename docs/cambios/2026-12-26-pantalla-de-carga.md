# Pantalla de carga en todas las ediciones

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Al elegir mapa sale una pantalla de carga con la estampa del mapa, una barra de avance real y consejos. No se entra hasta que está todo listo. Antes las láminas de los demonios, las armas y los sombreadores se leían en mitad de la horda y daban tirones.

- **Leer:** demonios de las 20 oleadas, armas, sonidos, taberna y San Miguel. En ordenador también los jefes; en web y móvil se siguen leyendo entre oleadas, para no llenar la memoria.
- **Levantar:** el mapa elegido.
- **Calentar:** cada sombreador se dibuja una vez, muy pequeño, por detrás de la pantalla, y la cámara da una vuelta al punto de salida.
- Sale una vez por mapa. Reintentar o repetir mapa entra directo.
- El cooperativo carga al abrir su menú, antes de buscar partida: quien se une entra con la partida en marcha.
- En el navegador de ordenador acaba con «HAZ CLIC PARA ENTRAR», porque sólo entrega el ratón tras un clic.
- La portada de arranque también lleva barra.

En el equipo de pruebas, sin tarjeta gráfica, el primer fotograma de la partida pasa de 4,7 s a 0,2 s en PC y de 2,4 s a menos de 0,1 s con el motor de la web. En un equipo real los tiempos serán otros: no se han medido.

## Dónde está

- `noche/arcade/pantalla_carga.gd`: todo. `noche/arena.gd` (`tras_carga`) decide cuándo sale.
- `noche/arcade/leyendas.gd`: `todas` evita soltar las láminas de los jefes en ordenador.
- `noche/portada/inicio.gd`: barra del arranque.
- `tools/arcade_web/prueba_navegador.cjs`: espera a la carga y hace el clic de entrada.

## Cómo comprobarlo

- `tools/prueba_arcade_carga.gd` (en `tools/equipo.py`).
- A mano: Nueva partida, elegir un mapa, y repetirlo después: la segunda vez no sale.

## Al integrar

- Las pruebas automáticas y `--solo` no la muestran (`con_carga`).
- Una lámina o un sonido nuevos que no estén en los manifiestos se apuntan en `SUELTAS`. Los `.gdshader` de `noche/arcade/` se calientan solos.
