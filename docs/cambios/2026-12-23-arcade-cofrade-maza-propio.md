# Cofrade pesado con maza: hojas propias

## Qué cambia y por qué

Añade 26 recortes RGBA propios del cofrade infernal pesado, separado del cofrade de vara. Se han usado las hojas de vistas 1536×864 y acciones 1152×1536 aportadas por Sebastián, sin incorporar otros monstruos. La mayoría de los metales, llamas y humo conservan el detalle de la hoja; el papel blanco se elimina por alfa y se enmascaran restos de la celda contigua. El eje corporal y las plantas de los pies se anclan independientemente del tamaño de la maza, las llamas y las cenizas.

Las seis perspectivas originales cubren las ocho direcciones mediante dos espejos seleccionados. Hay una pose direccional de marcha/reposo (la hoja no trae una secuencia de caminar), cinco poses de golpe de suelo, cinco de barrido, tres de daño, una pose adicional de recuperación y seis de muerte hasta cenizas. El ataque frontal/lateral usa las vistas reales disponibles o su espejo; detrás conserva la pose trasera real en lugar de fabricar una animación que la hoja no contiene.

## Dónde está

- `noche/arcade/recursos_propios/cofrade_maza.json`: manifiesto (anclas, 8 direcciones, listas de estados y escala de referencia de 244 px).
- `noche/arcade/recursos_propios/cofrade_maza/`: PNG transparentes.
- `tools/importar_cofrade_maza.py`: extractor reproducible, con las hojas originales privadas e ignoradas en `recursos_propios/fuentes/cofrade-maza-{vistas,acciones}.jpg`.

## Cómo comprobarlo

Ejecutar `python3 tools/importar_cofrade_maza.py` con las dos hojas originales presentes. Genera una plancha previa sobre fondo oscuro en `/tmp/cofrade-maza-qa.png`. Comprobadas las dimensiones, CRC de PNG, canal alfa, anclas, referencias válidas y las ocho entradas direccionales. No se ha modificado la IA ni la escena de juego; la prueba en combate corresponde a la integración del enemigo pesado.

## Al integrar

Usar alias `cofrade_maza` y estados `attack` (golpe) y `attack_sweep` (barrido); `walk` tiene una sola pose direccional (balanceo del motor opcional), `pain` tres y `death` seis. La cuarta pose de recuperación está disponible como `DANO4`. Cargar mediante ResourceLoader. Mantener el cofrade de vara y excluir las hojas fuente privadas de exportaciones públicas.
