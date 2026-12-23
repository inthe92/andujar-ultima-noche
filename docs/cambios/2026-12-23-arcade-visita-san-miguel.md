## Qué cambia y por qué

La iglesia de San Miguel se puede visitar desde el principio. Al caminar junto a la puerta física (no desde detrás del muro), cambia al interior original en el mismo mundo y cámara. Basta volver andando hacia la salida señalizada tras avanzar por la nave. La partida de la calle queda exactamente en pausa: no se cuentan segundos/regeneraciones, disparos, botín ni enemigos mientras se explora. Se conserva el estado de todos los actores, los suministros, armas, reservas y estadísticas. No hay suministros gratis en visitas. El final de la oleada 19 sigue introduciendo la última misa de 90 enemigos, también si se llega entonces a la puerta. En la misa final ya no hay salida previa a la victoria.

## Dónde está

- noche/arena.gd: portal físico visible a corta distancia, transición, regreso y rearme por distancia; interior montado sólo mientras se visita o juega la última misa.
- noche/partida.gd: visita libre con movimiento/salto usando las mismas colisiones, sin avance de la simulación de combate.
- noche/arcade/hud.gd: información de oleada en pausa en PC y móvil.
- tools/prueba_arcade_visita.gd: recorrido de entrada, interior, retorno, reentrada, conservación de estadísticas y transición final.

## Cómo comprobarlo

```sh
godot --headless --path . --script tools/prueba_arcade_visita.gd -- --centro --arcade --solo
godot --headless --path . --script tools/prueba_arcade_visita.gd -- --centro --arcade --solo --tactil
godot --headless --path . --script tools/prueba_arcade_iglesia.gd -- --centro --arcade --solo
```

## Al integrar

Sólo Arcade. No se toca la visita del modo Historia. El escenario usa el viewport principal, sin segundo lienzo ni segunda ciudad. El interior se libera al salir/reiniciar; no se reconstruyen los pools exteriores durante una visita. En móvil no se añade botón ni menú. Falta prueba física en iPhone/Safari.
