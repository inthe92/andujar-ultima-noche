# Récords personales del Arcade

## Qué cambia y por qué

Se guardan cuatro récords personales: mayor puntuación, mayor oleada alcanzada (incluido infinito), mejor racha de bajas y menor tiempo en vencer las 20 oleadas. La muerte registra puntos, ola y racha; no genera un tiempo de victoria. La victoria registra el tiempo de simulación al completar la vigésima ola, antes de entrar en infinito. Una muerte en infinito nunca altera ese tiempo. Reiniciar quita el mensaje de nuevo récord, no los datos. No hay cuentas, clasificaciones en red ni telemetría.

## Dónde está

- `noche/arcade/records.gd`: JSON local en `user://arcade-records.json`, migración segura de `arcade-record.txt` sin borrar el anterior, escritura a archivo temporal y renombrado. Una ruta inaccesible deja los récords de la sesión en memoria; un archivo incorrecto no bloquea la partida.
- `noche/arena.gd`: registra en las transiciones reales a victoria/derrota, incluyendo oleada, racha y tiempo sólo al vencer la campaña arcade completa.
- `noche/arcade/hud.gd`: muestra récords en título (si existen), pausa de escritorio y final, con mensaje que identifica sólo las marcas batidas. En táctil conserva sin cambio los botones y el menú de pausa de ajustes. Texto ajustado al ancho.

## Cómo comprobarlo

`godot --headless --path . --script res://tools/prueba_arcade_records.gd` prueba 10 casos de récord, migración, corrupción, almacenamiento no accesible, victoria, derrota, infinito y persistencia. `godot --headless --path . --script res://tools/prueba_arcade_records_integracion.gd -- --centro --arcade --tactil --solo` fuerza estados finales en la escena real y acciona los botones existentes en vertical/horizontal, usa un archivo de prueba temporal. Para evitar migraciones incidentales durante el test, el checkout aislado utilizó un nombre de carpeta de datos distinto, que no forma parte del cambio final. Godot 4.7.2 macOS headless y Metal: cero fallos; capturas de victoria a 1053×486 y 486×1053 y de derrota vertical revisadas sin solapes. Se probaron transiciones reales y no una partida de 20 minutos completa.

## Al integrar

Sólo Arcade. Preservar el contexto del hook de arena si hay otros cambios de gameplay. No precisa backend ni permisos nuevos. En web la persistencia depende del almacenamiento local que Godot pueda usar para `user://`; se tolera que falle. No se verificó un iPhone físico ni la retención del navegador tras borrar sus datos. Los récords no se comparten entre navegadores/dispositivos.
