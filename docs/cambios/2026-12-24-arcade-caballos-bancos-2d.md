# Caballos y bancos Arcade como sprites direccionales

## Qué cambia y por qué
Convierte los once bancos de forja y ocho caballos decorativos en sprites de ocho direcciones rasterizados desde sus modelos originales. Conserva sus proporciones, orientación, posición, colisiones de los bancos y la atribución CC BY 4.0 de abhayexe. No toca vehículos, cableado ni Historia.

## Dónde está
`noche/arcade/decoracion_2d.gd`, `decoracion_2d.gdshader` y tres atlas; herramientas de exportación y rasterizado reproducible en `tools/`.

## Cómo comprobarlo
`tools/prueba_decoracion_2d.gd` y `tools/prueba_arcade_rendimiento.gd` con el mapa Arcade: 0 fallos. 50.304 triángulos máximos agregados frente a 38, once colisiones intactas y tres mallas/materiales compartidos.

## Al integrar
No altera el modo Historia ni objetos interactivos. Revisar visualmente posición y orientación en equipos de destino; no se infieren FPS a partir de triángulos.
