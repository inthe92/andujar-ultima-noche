# Petardos, Caos, continuar partida, marca de acierto y barriles

## Qué cambia y por qué

Fallos de reglas de la auditoría, reproducidos antes de corregirlos:

- **Petardos.** No se reponían nunca. Ahora cada cuatro cajas de munición soltadas por la horda dan uno, hasta cinco. Las cajas que tira el propio jugador no cuentan.
- **Caos.** El combo se paraba en 99 y el Caos dejaba de activarse tras la baja 96. Ahora la racha no tiene tope.
- **Aviso del Caos.** Prometía ráfaga gratis con cualquier arma. Ahora depende del arma en mano. La regla no cambia.
- **Continuar partida.** Todas las especies volvían a presentarse en fila. Ahora las de oleadas superadas se dan por vistas.
- **Marca de acierto.** Salía cuando un demonio hería a otro. La baja se sigue contando.
- **Barriles.** Un cohete los hace explotar y cada barril prende a los que alcanza. Son ocho como mucho y ninguno explota dos veces.

## Dónde está

`noche/arcade/botin_municion.gd`, `director.gd`, `checkpoint.gd`, `demonios.gd` (`dar_por_vistas`), `resaca.gd` (`dano`, parámetro `rival`), `brutal_acciones.gd` (`detonar_barriles`), `cohetes.gd` y `noche/partida.gd`.

## Cómo comprobarlo

`godot --headless --path . --script res://tools/prueba_arcade_reglas_auditoria.gd -- --centro --arcade --solo` debe terminar en `0 fallos`.

## Al integrar

- El formato de guardado no cambia y los guardados anteriores siguen valiendo. Uno nuevo con racha superior a 99 no lo acepta una versión anterior del juego.
- Quien añada daño entre demonios debe pasar `rival=true`.
