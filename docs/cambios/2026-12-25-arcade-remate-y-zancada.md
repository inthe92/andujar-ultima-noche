# El remate golpea, sangra y tumba a la vez, y la marcha deja de temblar

## Qué cambia y por qué

- **Remate.** La víctima empezaba a caer en 0,00 s y la sangre salía en 0,34 s, pero el puño llegaba en 0,38 s. En primera persona (web, móvil y jefes) la patada llega en 0,64 s, aún más tarde. Ahora la víctima aguanta en su pose de dolor, y caída, sangre y sonido empiezan con el golpe. La toma sigue durando 1,28 s y el daño y las reglas no cambian.
- **Marcha.** Romero, romera, cofrade y corcel completaban sus cuatro poses cada 64 cm: entre 15 y 28 por segundo. Ahora cada uno tiene su zancada y pasa entre 8 y 11.

Nazareno y tamborilero no tienen pose de dolor: esperan en su primera pose de caída. No hay arte nuevo.

## Dónde está

`noche/arcade/brutal_acciones.gd` (`CONTACTO_PUNO`, `CONTACTO_PATADA`), `noche/arcade/demonios.gd` (`retener_muerte`, `avanzar_muertes`, `ZANCADA`), `noche/arcade/remate_tercera.gd` y `noche/impactos.gd`.

## Cómo comprobarlo

1. `godot --headless --path . --script res://tools/prueba_arcade_remate_sincronia.gd -- --centro --arcade --solo` mide los tres momentos con cámara externa, en táctil y con un jefe, y las poses de marcha. Debe terminar en `0 fallos`.
2. `prueba_fragmentos_demonios` espera ahora 0,7 s, porque la sangre llega más tarde en primera persona.
3. Pendiente: verlo en pantalla. La zancada está elegida por números, no a ojo.

## Al integrar

Si cambian los dibujos o la duración del remate, ajusta las dos constantes de contacto.
