# Armas recogibles giratorias sobre el suelo

## Qué cambia y por qué
Las seis armas de las calles utilizan 48 vistas propias de la hoja de Sebastián (2048×1152), con fondo blanco y sombra de estudio retirados. Cada arma comparte escala en sus ocho perspectivas; gira una vuelta cada 1,8 segundos con un pequeño desfase. El eje y la base de las celdas están alineados, así que las armas no flotan ni cambian de tamaño al girar. Se excluye el revólver de la primera fila, que no está en el arsenal; la pistola sigue siendo el equipo inicial.

## Dónde está
- `noche/arcade/recursos_propios/pickups_armas_giro.png`: atlas 1024×768 RGBA, ocho columnas por seis filas de 128×128, en orden escopeta doble, escopeta de corredera, fusil, motosierra, desbrozadora, lanzacohetes.
- `noche/arcade/pickups.gd`: asignación explícita de filas al lote de seis instancias, giro y anclaje junto al pavimento.
- `tools/importar_armas_suelo_giro.py`: extractor reproducible de la hoja original privada.
- `tools/prueba_arcade_pickups.gd` y `tools/arcade_web/verificar.py`: validación de perspectivas, recogida, dimensiones y exportación.

## Cómo comprobarlo
`python3 tools/importar_armas_suelo_giro.py` verifica las 48 regiones RGBA, recorte, eje y margen. `godot --headless --path . --script tools/prueba_arcade_pickups.gd -- --centro --arcade --solo` comprueba las seis armas, ocho perspectivas, lote y recogida. La prueba con render gráfico permite comprobar los sprites sobre la calle.

## Al integrar
Exportar el atlas nuevo y conservar la hoja original fuera del PCK. No se crean nuevas luces, materiales por arma, nodos por arma, colisiones ni drawcalls. No se modifica la vista de arma en primera persona, munición, posición de los objetos, suministros, Historia ni iglesia. El reloj de giro se detiene durante las visitas a San Miguel.
