# Retirada de los diez recambios de desbrozadora del Centro

**Fecha** · 2026-12-21
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se han retirado los diez cabezales repartidos por las calles del Centro y su leyenda del mapa. Los otros siete suministros fijos mantienen sus posiciones. El cabezal sigue durando diez bajas y los recambios del inventario siguen disponibles. Con la reserva vacía, el aviso indica «CABEZAL ROTO · SIN RECAMBIO».

## Dónde está

- En [centro.tscn](../../noche/centro.tscn) se retiraron los nodos `Cabezal_13` a `Cabezal_22` de `Centro/Suministros`.
- `noche/arena.gd` ajusta la leyenda y `noche/noche.gd` actualiza el aviso. La decisión queda recogida en `docs/encargo.md`.
- En `noche/portada/archivo.gd`, `leer` reconoce los guardados de 17 suministros. Conserva los siete primeros estados y descarta en memoria los diez últimos, correspondientes a los cabezales retirados.

## Cómo comprobarlo

1. Abre Historia y revisa el mapa del Centro. Comprueba que no hay recambios en las calles. Carga una partida anterior que tenga un cabezal en reserva y comprueba el inventario.
2. En Windows con Godot 4.7.2 se restauró una partida de prueba anterior con un recambio en reserva, un suministro recogido junto a un vehículo y dos tiempos de reaparición. Se conservaron todos esos datos. Las tres pruebas siguientes terminaron sin fallos.

```sh
godot --headless --script res://tools/prueba_historia.gd -- --centro --solo --historia
godot --headless --script res://tools/prueba_botin.gd -- --centro --solo --vuelo
godot --headless --script res://tools/prueba_centro.gd
```

## Al integrar

Integra la escena junto con el lector de partidas. Si se reordenan los siete suministros restantes, revisa la correspondencia de los guardados antes de fusionar. Arena y Travesía conservan su distribución de objetos. La lectura deja intacto el archivo original.
