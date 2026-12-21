# Dónde modificar la campaña de escritorio

Rutas relativas a la raíz de `codex/mountains-escritorio`. Comprueba `project.godot` al cambiar de rama.

| Sistema | Punto de entrada | Precaución al tocarlo |
|---|---|---|
| Inicio y ajustes | `noche/portada/inicio.tscn`, `menu.gd`, `ajustes.gd`, `mando.gd` | La escena se carga en segundo plano. Verificar F5, pausa, teclado, ratón y mando. |
| Ciudad | `noche/centro.tscn`, `centro.gd`, `arquitectura.gd` | Conservar las ediciones manuales. Validar navegación, colisiones y altura del pavimento. |
| Simulación | `noche/arena.gd`, `partida.gd`, `armas.gd` | Historia comparte código con Arena y otros modos. Comprobar el alcance de cada cambio antes de tocar reglas comunes. |
| Misiones | `noche/historia.gd`, `relato.gd`, `diario.gd`, `desarrollador.gd` | Separar lógica, representación y entradas. Los índices de misión forman parte de los guardados. Revisar los accesos del editor. |
| Inventario y teléfono | `noche/inventario.gd` | El mapa consulta destinos de Historia. Una partida sin armas debe mostrar el inventario vacío. |
| Objetos | `noche/suministros/Hallazgo.tscn`, `recogida.gd`, `tools/suministros.gd`, `tools/vehiculos.py` | Los coches usan los nodos Tapa y Luna0 a Luna5. El orden, la posición y el nombre pueden afectar a partidas antiguas. |
| Cuerpos | `noche/infectados/cuerpo_caido.gd`, `noche/relato.gd`, `noche/suministros/AgenteCaido.tscn` | Mantener nombres de huesos, comprobar reacción y reposo con `tools/prueba_cuerpos.gd`. |
| Guardados | `noche/portada/archivo.gd` | Un manual y dos automáticos en user://. Mantener la conversión de 17 a 7 suministros. Probar en una carpeta aislada. |
| Farolas | `noche/objetos/ollerias/`, `noche/ambiente/dispersion.gd` | Conservar el grupo farola_ollerias, la referencia Luz y su atenuación individual. |
| Pruebas | `tools/prueba_historia.gd`, `prueba_centro.gd`, `prueba_botin.gd` | Rutas completas, geometría y objetos. El recorrido automatizado no mide FPS ni comprueba el aspecto. |

Para una zona nueva, preferir una subescena con raíz propia. Al editar el mismo mapa, anotar la ruta de cada nodo. Evitar regenerar el conjunto de la ciudad y revisar el diff de Godot antes del commit.
