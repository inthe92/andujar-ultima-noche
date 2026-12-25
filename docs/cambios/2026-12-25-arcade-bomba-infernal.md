# La Bomba Infernal y sus tres niveles

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Un objeto raro que se guarda y se detona cuando se quiere. Sales disparado al cielo, eliges dónde caer montado en la bomba y la explosión barre toda la ciudad, jefe incluido. El mundo no se detiene mientras vuelas.

Es también la mejora más cara de La Taberna:

| Nivel | Precio | Cuántas salen | Qué hace |
|---|---|---|---|
| Sin comprar | — | Una por noche, desde la oleada 7 | Un hongo. Cae todo lo que hay en la calle |
| 1 | 60.000 CR | Una cada 6 oleadas | Lo mismo |
| 2 | 90.000 CR | Una cada 6 oleadas | Dos hongos. Arrasa 3 oleadas enteras, con sus jefes |
| 3 | 140.000 CR | Una cada 6 oleadas | Siete bombas se abren de la tuya: ocho hongos y 10 oleadas |

Las oleadas arrasadas pagan los créditos de sus demonios y jefes, sin racha. No dan una mano de reliquias por cada una: dan una sola, más fuerte por cada oleada saltada. La cuenta empieza en la oleada en curso y nunca pasa de la 19, así que La Falsa Virgen siempre se pelea.

## Dónde está

- `noche/arcade/bomba_infernal.gd`: reglas, vuelo, cámara y dibujo. `OLEADAS`, `HONGOS`, `AEREAS` y `ALTURAS` reúnen lo que cambia por nivel.
- `noche/arcade/bomba_atomica.gd` (modelo) y los shaders `bomba_atomica`, `bomba_hongo`, `bomba_fuego` y `bomba_suelo`.
- `director.arrasar()` da por limpias las oleadas; `director.tamano()` dice cuántos demonios lleva cada una.
- El artículo `bomba` de `noche/arcade/taberna.gd`, con un texto por nivel.
- `recursos_propios/bomba_atomica.png` y `bomba_infernal.png` salen de `tools/importar_bomba_atomica.py` con la lámina de Sebastián.
- Controles: tecla B, pulsar el stick derecho o el botón táctil.

## Cómo comprobarlo

1. Desde la oleada 7, busca la columna de fuego en los tejados. Coge la bomba y detónala.
2. `tools/prueba_arcade_bomba.gd` cubre aparición, guardado, vuelo, barrido, jefe y San Miguel. `tools/prueba_arcade_bomba_niveles.gd` cubre precios, oleadas, recompensa, tope y punto de control.
3. Los tres niveles se capturaron con el motor real en apaisado, y los niveles 1 y 3 también en vertical, con renderizado por software. Pendiente: medir en iPhone y Android reales, sobre todo los ocho hongos del nivel 3.

## Al integrar

El punto de control añade `arcade_bomba` y `bomba_proxima`, ambos opcionales: los guardados anteriores siguen valiendo. La cartera de La Taberna no cambia de formato.
