# Arcade · recursos gráficos romeros y barriles animados

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Se extraen técnicamente las siluetas de tres láminas creativas del usuario, retirando el papel blanco y los rótulos sin redibujar los motivos. El atlas de 768×640 tiene 27 celdas (cartuchos en tres variantes de color para distinguir los mismos tipos de munición, botiquín, bota, cáliz, sellos, medallas, vara, ornamentación y UI); los dibujos decorativos de objetos 3D se conservan disponibles sin sustituir el atrezzo 3D de la ciudad. El atlas de barriles de 1024×768 conserva los ocho fotogramas de la animación aportada y tres variantes vivas adicionales, con el mismo pivote de suelo. Los dos PNG pesan aproximadamente 1,2 MiB en total.

- Cartuchos, balas y células: se sustituye el cuerpo+cinta de las 36 cajas por un único MultiMesh de 36 quads transparentes con selección de celda por instancia. La recogida y las reservas conservan sus valores y condiciones.
- Premios: el mismo lote de 8 muestra bota (Berserk), botiquín (megasalud), cáliz (invulnerabilidad) y sello del romero (Caos). No hay nuevas recompensas, colisiones ni emisores.
- Medallas de los enemigos de Arcade: se usa una de las tres ilustraciones según el identificador de autor, conservando velocidad, tamaño de impacto y la piscina original de proyectiles. Historia mantiene su imagen anterior.
- HUD: pequeños iconos de munición y salud en paneles horizontales suficientemente anchos.
- Barriles: las cuatro variantes de apariencia no modifican el daño ni la reacción en cadena existente. La detonación sigue siendo instantánea; únicamente la presentación pasa por mecha, daño, tres rupturas (0,62 s) y dos estados de restos. Se reutilizan las mismas ocho plazas del lote, sin física de restos ni partículas adicionales. Los motivos verdes y amarillos son exclusivamente cosméticos.

## Dónde está

`noche/arcade/recursos_propios/{objetos_romeros.png,barriles_romeros.png,atlas_sprite.gd,atlas_sprite.gdshader}`. Integración en `noche/arcade/{botin_municion,brutal_acciones,hud_romero}.gd` y `noche/cofradia.gd` sólo en la rama Arcade. Preparación reproducible con `tools/preparar_objetos_romeros.py`, `tools/preparar_barriles_romeros.py` (Pillow y NumPy). Las tres láminas completas se guardan en `recursos_propios/fuentes/`, excluidas de Git.

## Cómo comprobarlo

Composición de revisión sobre fondo oscuro y anclas de suelo: 27 recortes de objetos, 11 fotogramas/variantes de barriles, fondos transparentes y ausencia de etiquetas exteriores. `tools/prueba_arcade_municion.gd` y `tools/prueba_arcade_objetos.gd` pasan sin fallos en headless; el segundo revisa los atlas, celdas de medalla, contratos de piscinas y tabla temporal. El renderer dummy no devuelve datos de GPU; la prueba gráfica Metal a 960×540 confirmó la lectura real de `MultiMesh` por instancia y generó capturas del escenario y la fase de detonación, también con 0 fallos.

## Al integrar

Sólo materiales y render de Arcade; no se cambia mapa, misiones nativas, controles, armas, duración de oleadas, economía, explosiones, daño ni físicas. Las láminas completas no se exportan; los PNG preparados son los únicos recortes de arte distribuidos. El shader atlas no depende de Forward+, texturas de pantalla ni efectos avanzados. Mantener el límite de 36 cajas, 8 premios y 8 barriles.
