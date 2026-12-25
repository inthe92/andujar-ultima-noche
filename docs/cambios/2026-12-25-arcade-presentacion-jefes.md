# Presentación de los jefes

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Los jefes aparecían sin más, a veces a la espalda. Ahora la cámara vuela hasta él, hace su gesto de ataque, cae el rótulo con su nombre y vuelve a tus ojos mirándolo. Dura 3,4 segundos en leyendas y jefes de cada cinco oleadas, 2,1 en los corrientes y 4,3 en La Falsa Virgen. El jefe siempre sale con la calle limpia, así que no corta ninguna pelea. Se salta con una pulsación nueva de disparo, salto, patada, esquiva o petardo.

Los jefes en pareja salen juntos en el mismo plano.

## Dónde está

- `noche/arcade/presentacion.gd`: tiempos, encuadre, cámara y rótulo.
- `director.actualizar` la lanza al sacar al jefe. `director.toma()` dice si la cámara no es la del jugador, y esconde arma y HUD.
- `noche/partida.gd` salta la IA de quien lleve `presenta`. `noche/noche.gd` dibuja los sprites para la cámara de la toma.
- Usa las posturas de ataque que ya tenía cada jefe. No hay fotogramas nuevos.

## Cómo comprobarlo

1. Acaba con todos los demonios de una oleada. Debe salir la presentación y devolverte el control mirando al jefe.
2. `tools/prueba_arcade_presentacion.gd` recorre todas las leyendas: cámara fuera de muros, jefe quieto, jugador intacto, salto con pulsación nueva y control devuelto.
3. Capturas del motor real en apaisado de cinco jefes, y en vertical de dos.

## Al integrar

Una prueba que saque al jefe con `director.actualizar` y quiera pelear ya debe llamar antes a `presentacion.limpiar()`. Con `sacar_jefe` directo no hace falta.
