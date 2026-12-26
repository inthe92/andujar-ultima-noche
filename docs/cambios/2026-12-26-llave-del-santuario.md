# El Santuario ya se puede abrir

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

El Santuario pedía completar los tres mapas anteriores, pero el tercero aún no existe: nadie podía abrirlo jugando.

- Mientras falte el tercer mapa, se abre al completar la Plaza y el Puente. El tramo de prueba de La Subida no cuenta.
- `?pruebas` en la web y `--pruebas` en PC y Steam Deck abren ahora todos los mapas, no sólo el tramo.

## Dónde está

- `noche/arcade/mapas.gd` (`piden`), `noche/arcade/hud.gd` (cartel y candado) y `noche/arena.gd` (opción de pruebas).

## Cómo comprobarlo

- `tools/prueba_arcade_santuario.gd`.
- Abrir la web con `?pruebas`: el cuarto cartel aparece sin candado.

## Al integrar

- Al terminar La Subida y darle su `id` en la lista, vuelve a pedir los tres. A quien ya hubiera abierto el Santuario se le cerraría hasta completar el tercero: decidir entonces si se le respeta.
