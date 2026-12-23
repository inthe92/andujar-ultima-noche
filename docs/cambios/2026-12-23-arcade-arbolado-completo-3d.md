# Árboles tridimensionales de la ciudad de Arcade

**Fecha** · 2026-12-23
**Rama** · `arcade/ultima-resaca`

## Qué cambia y por qué

Se auditan los 67 árboles de la ciudad. Los 47 naranjos y plátanos ya tenían sustitutos 3D con tronco y follaje fijo. Faltaban 14 almeces (incluidos dos directamente bajo la raíz del mapa) y 6 jacarandas, representados por sprites orientados a cámara. Se incorporan dos variantes originales ligeras de cada especie. Troncos, raíces, bifurcaciones y ramas con geometría facetada; copa compuesta por planos de hojas pequeños, cruzados y fijos en el espacio, con texturas procedurales recortadas. Las jacarandas incluyen pequeñas inflorescencias lila en las copas. No se reutiliza el sprite original para el dibujo visible. Las variantes se eligen con semilla de nombre, sin aleatoriedad por ejecución.

## Dónde está

- `noche/objetos/Almez.tscn` y `Jacaranda.tscn`: sustitución usando el mismo sistema que naranjos y plátanos. Conservan el tipo Sprite3D únicamente como anclaje invisible de compatibilidad para la lógica de posición, escala, alcorques y colisiones existentes; el dibujo visible es una malla y los anclajes nuevos tienen billboard desactivado.
- `noche/objetos/sustituto_atrezzo_3d.gd`: añade dos familias, conserva la iluminación existente para follaje y sólidos.
- `noche/atrezzo/Arboles3D_Hojas/{Almez,Jacaranda}{1,2}.tscn/.res`, materiales de corteza y follaje: dos superficies por árbol, 870 tris (almez), 788 tris (jacaranda), materiales compartidos entre variantes. El árbol no orienta sus hojas a la cámara. No se incorporan sombras dinámicas costosas: se mantiene el criterio y las sombras de contacto existentes.
- `tools/modelar_almeces_jacarandas.gd`: regeneración determinista de recursos locales originales. Ejecutar Godot headless `--path . --script res://tools/modelar_almeces_jacarandas.gd`.
- `tools/prueba_arbolado_y_contenedores_3d.gd`: auditoría en el mapa real de instancias, tamaños, mallas, recorte alfa de follaje, ocultación de sprite y contenedores existentes. Capturas desde puntos despejados.

## Cómo comprobarlo

Godot 4.7.2 macOS Apple M3. `--headless --path . --script res://tools/prueba_arbolado_y_contenedores_3d.gd -- --centro --visita` dio 67 árboles, 4 contenedores y 0 fallos; el mapa mantiene 36 alcorques, 209 hojas y 18 jardineras. Las posiciones, escalas y orientaciones guardadas no se cambian (`centro.tscn` intacto), ni se modifica el cálculo de colisión previa del tronco. La prueba gráfica inicial no encontró punto de vista despejado porque la comprobación de visibilidad apuntaba al propio tronco; se corrigió la prueba para apuntar a la copa desde una posición no bloqueada. Pendiente valoración visual humana y medición de rendimiento en Steam Deck.

## Al integrar

Sólo rama Arcade. No se modifica la Historia original ni archivos de otros checkouts. Los modelos y texturas son procedurales propios; no necesitan recursos de terceros. Los recursos previos de naranjos y plátanos permanecen intactos.
