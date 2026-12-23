# Munición física, pistola de respaldo y mejora de daño
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita que el arsenal se siga consiguiendo por nivel, que los zombis suelten munición y que la pistola sea infinita, pero débil sin mejorar. Se empieza solamente con pistola y sin munición de las otras armas. La pistola recarga gratuitamente, causa 12 puntos base de daño de torso y se beneficia de las mejoras de daño, cadencia, alcance y explosión. Al desbloquear un arma se entrega un cargador y reserva inicial. Las armas de fuego posteriores usan reservas finitas; incluso plasma y BFG. Sierra y hacha siguen siendo alternativas de proximidad sin munición.

Cada dos bajas aproximadamente y los élites generan cajas recuperables a pie: cartuchos (rojo), balas (amarillo) y células (verde). Elegir el tipo favorece el arma usada, con variación; se pueden acumular reservas antes de desbloquear las armas. Las cajas expiran a 70 s, y se reutiliza un máximo de 36 en dos lotes MultiMesh. La recogida requiere proximidad y no atravesar obstáculos. No se repone munición por baja ni por ola; se retiran los suministros de munición preexistentes del mapa solo en Arcade. Durante el caos, los disparos no descuentan munición mientras haya cargador, pero ya no regala automáticamente cargadores completos. Las flores y medallas siguen siendo ataques enemigos. La barra XP se mantiene directa.

## Dónde está
- `noche/arcade/botin_municion.gd`, `director.gd`, `resaca.gd`.
- `noche/armas.gd`, `partida.gd`, `arena.gd`, interfaz Arcade.
- `tools/prueba_arcade_municion.gd`.

## Cómo comprobarlo
Prueba Godot 4.7.2 real, headless/Metal: pistola infinita, daño base y mejorado, caja física sin transferencia remota, recogida por familia, ausencia de regalos entre oleadas, BFG vacía y recarga consumiendo reserva, máximo 36 cajas: 0 fallos. Las diez pruebas de Arcade pasan. Equilibrado inicial pendiente de partida humana completa.

## Al integrar
Solo Arcade, sin exportar o publicar. Recursos locales de Brutal Doom siguen ignorados.
