# La horda crece con las reliquias

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

En partidas simuladas, con reliquias el daño recibido no subía entre la oleada 1 y la 20, los jefes duraban de 1,5 a 8 s de pelea y las reliquias se acababan hacia la oleada 15. Seba aprobó estos cambios tras ver el informe:

- Cada nivel de reliquia de arma da a los demonios corrientes un 15 % más de vida y un 1,5 % más de daño. Los grupos llegan a 14 en vez de 6. El total de cada oleada y el tope de 36 vivos no cambian.
- Desde la oleada 3, un jefe no pierde más del 4 % de su vida por segundo. Aturdido, baja la mitad que antes en cada parada. El remate final mata igual.
- La escopeta está abierta desde el principio.
- Subir de nivel cuesta 8+8n bajas en vez de 4+4n.
- Arreglo: con el Pacto de sangre (60 de vida máxima), la motosierra ya no suelta botiquines que no se pueden coger.

Con las reliquias desactivadas, la horda y los jefes quedan como estaban. Los sellos y el arreglo valen siempre.

## Dónde está

- `noche/arcade/bendiciones.gd`: `DUREZA`, `PEGADA`, `dureza()`, `pegada()`, `grupo()`, `tope_grupo()`, `bajas_nivel()`.
- `noche/arcade/resaca.gd`: `TOPE_JEFE`, `TOPE_DESDE`, `reducir_vida()`, `reponer_aguante()`.
- `noche/arcade/director.gd`: `empezar()`, `planificar_grupos()`, `coronar()`, `nacer()`, `actualizar()`.
- `noche/arcade/pickups.gd`: `REQUISITO`. `noche/arcade/botin_municion.gd`: `baja()`.

## Cómo comprobarlo

1. `tools/prueba_arcade_horda_reliquias.gd` cubre cada regla.
2. `tools/prueba_arcade_olas.gd` espera ahora la escopeta abierta en la primera oleada.
3. También cambian las esperas de `prueba_arcade_pickups.gd` y `prueba_arcade_reliquias.gd` por la escopeta abierta y el nuevo coste de nivel.
4. Pasan las 90 suites y las seis comparaciones de Historia (en Linux, sin pantalla). La prueba del humo de la bruja depende del azar: falló una vez suelta (7 de 12) y pasó en todas las demás.
5. Doce partidas automáticas completas, tres por perfil: de 0 a 2 caídas de media según el perfil (antes, 0), jefes de 15 a 32 s de pelea desde la oleada 3, hasta 31 demonios vivos de media en la oleada más llena, reliquias hasta la oleada 16 a 20 y de 17 a 25 minutos por partida.

Pendiente: probarlo una persona, en ordenador y en móvil. El jugador automático no esquiva ni usa el escenario; sirve para comparar reglas.

## Al integrar

No cambia el formato de los guardados. Si los demonios parecen esponjas, bajar `DUREZA` a 0,08 y subir la cantidad.
