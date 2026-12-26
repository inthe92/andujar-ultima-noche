# La Subida: más calma y carreta que se conduce

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián probó el tramo y era demasiado caos. También propuso que, al subir a la carreta, se pase a tercera persona y se conduzca.

**Conducir**

- Al subir, la vista pasa detrás de la carreta. El movimiento la lleva adelante, atrás y a los lados; la mirada apunta el cañón y una guía en el suelo marca los tres primeros rebotes.
- El cañón lanza una bola cada medio segundo y no gasta munición. A pie ya no salen bolas: se juega con las armas de siempre.
- Los golpes se los lleva la carreta. Rota, deja de conducirse hasta arreglarla.
- Los demonios de delante la frenan y se les atropella. A un jefe aturdido se le remata embistiendo; también se puede bajar y rematar a mano.
- Se baja saltando, hacia el lado que se pulse.
- Sin nadie encima sigue subiendo sola, como antes.

**Linces**

- Tiran de ella dos linces espectrales con alas de cuervo, dibujados por Sebastián: galopan según la velocidad, se apagan si se rompe y atropellan a quien pillan.
- Miran los dos hacia el mismo lado: el de la curva o el del volante.
- Sólo hay lámina de espaldas. Vistos de lado o de frente se deshacen, en vez de enseñar un dibujo que no toca.
- La cámara va detrás de la carreta y acompaña a medias al cañón, para no meterse entre los árboles.

**Carreta rehecha**

- La anterior era un montón de losas sueltas, runas y costillas: desde arriba no se leía. Ahora son pocas piezas grandes: tarima de una losa, costados de obsidiana con remate de hueso, costillar abierto, sepulcro con el verso, sudario arrastrando, estelas de escudo y ruedas con llanta.
- Las láminas de Sebastián se ven enteras y con filtrado suave, en vez de partidas y pixeladas.
- Arreglo: `luz()` enciende como ventana lo azulado que pase de 2,4 m de cota y en la cuesta manchaba la carreta de naranja. La carreta usa `luz_fria`.

**Calma**

- Hordas a la mitad (`GENTIO` de 2,5 a 1,3), en filas de tres o cuatro y con catorce demonios a la vez como máximo.
- Menos tiradores (del 28 % al 10 %), sin grietas de lava y lava perseguidora más lenta.
- Bolas: 24 como máximo, 6 rebotes y 3,4 segundos.
- Conduciendo se esconden las columnas de luz y las flechas de las armas, el aro de letras y casi todo el círculo del suelo, que tapaban el camino.

## Dónde está

- `noche/arcade/carreta_mando.gd` (nuevo): mandos, cámara, protagonista y guía. Se engancha en `carreta.gd`, `noche/partida.gd` (entrada y daño) y `noche/arena.gd` (cámara y arma oculta).
- `noche/arcade/subida.gd` y `director.gd`: ritmo de la horda.
- `noche/arcade/carreta_lince.gdshader` y `subida/lince_espalda.webp`, preparada con `tools/importar_subida.py linces`. La lámina completa queda en local.
- `hud_metal.gd`, `hud.gd`, `indicador_remate.gd`, `pickups.gd` y `carreta_circulo.gdshader`: lo que se ve al conducir. El escudo del panel muestra la carreta.
- El protagonista usa la hoja de ocho direcciones que ya tenía el remate.

## Cómo comprobarlo

- `tools/prueba_arcade_subida.gd`: subir, conducir, girar, cañón, golpes, atropello, remate del jefe y bajada.
- Un piloto automático que sólo conduce completa el tramo en unos cinco minutos, con ocho demonios a la vez como máximo. No se ha medido rendimiento con tarjeta gráfica.

## Al integrar

- Faltan las láminas de los linces de perfil y de frente.
- El tramo sigue escondido tras `?pruebas` y `--pruebas`. Sólo conduce el primer jugador: el mapa no entra en cooperativo.
