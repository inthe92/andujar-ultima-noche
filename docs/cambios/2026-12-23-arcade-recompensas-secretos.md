# Recompensas propias y secretos

## Qué cambia y por qué

Diez recortes nuevos aportados por Sebastián: cartuchos, balas, bolsa sanitaria, chaleco, cáliz, combustible, cruz, baúl, armadura pesada y escudo. Los suministros, botín y premios aprovechan el mismo atlas transparente de 768×640 y los mismos MultiMesh. Las medallas de ataque no cambian (20 celdas idénticas a la versión previa). No se incluyen cohetes ni munición nueva para armas inexistentes.

Cinco tesoros de un solo uso repartidos hacia los ramales de la ciudad y colocados sobre la componente de navegación alcanzable, a más de quince metros del inicio y separados de los suministros habituales. Cruz: Berserk de 15 s y +25 de vida; baúl: megasalud y +45 de armadura; escudo: invulnerabilidad de 10 s; combustible: Caos de 15 s; armadura pesada: restaura al 100 %. Se recogen pasando al lado con línea de visión, sin XP ni menús. Los premios de enemigos y los secretos comparten la definición de efectos. Los secretos no reaparecen durante esa partida ni pasan a la iglesia.

## Dónde está

- `noche/arcade/recursos_propios/objetos_romeros.png`: atlas actualizado.
- `tools/actualizar_atlas_recompensas.py`: extractor reproducible, usa la hoja privada e ignorada `recursos_propios/fuentes/recompensas-nuevas.jpg`.
- `noche/arcade/pickups.gd` y `brutal_acciones.gd`: ubicación, recogida, efectos compartidos y presentación.

## Cómo comprobarlo

Las pruebas `tools/prueba_arcade_pickups.gd` y `tools/prueba_arcade_objetos.gd` abren la escena real de Centro con `-- --centro --arcade --solo`. Godot 4.7.2 headless: cero fallos en ambas. Compatibilidad OpenGL sobre Metal: prueba de pickups sin fallos y cinco capturas de los secretos en posición real. Verifica los 34 objetos iniciales, los cinco poderes al pasar por ellos, la recogida única, alcance, munición, transición al interior y reinicio. El extractor valida que las 20 celdas no modificadas conservan cada píxel, incluido el alfa. La prueba no mide FPS sostenidos ni prueba dispositivos táctiles físicos.

## Al integrar

Mantener dimensiones, shader de atlas, IDs y reserva de cinco armas más 29 suministros/secretos: son dos lotes de mapa, sin nodos nuevos por premio. El Berserk conserva el efecto original de potenciar patadas; su curación está disponible para móviles aunque no usen patadas. Las hojas fuente permanecen fuera del repositorio y las exportaciones.
