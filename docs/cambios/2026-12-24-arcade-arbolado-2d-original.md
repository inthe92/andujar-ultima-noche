# Todos los árboles visibles de Arcade vuelven a 2D original

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (41035c4)

## Qué cambia y por qué

En Arcade el gestor de incendios ya había sustituido 42 naranjos y cinco plátanos por sprites animados. Quedaban 14 almeces y seis jacarandas dibujados en 3D. Ahora los 20 restantes se dibujan mediante un segundo lote MultiMesh de 20 quads con el atlas original `andujar/atlas/arbolado_centro.png`: recortes, proporciones y anclaje correspondientes a cada especie, orientación vertical a cámara, ligera brisa igual que los otros árboles 2D y alfa recortado, sin nueva luz ni sombra dinámica. No se repinta el atlas ni se introduce un árbol genérico. Se incluyen dos almeces que están directamente bajo la raíz del mapa.

Los 47 ejemplares de especies con hoja propia de fuego conservan sus seis fases de incendio, límite de seis simultáneos y tocón. Los 20 adicionales conservan su propio sprite sano; no se fabrican fases de incendio para especies sin hoja original. Las mallas 3D ocultas siguen residentes por seguridad para no invalidar escena, materiales, marcadores ni restauración, pero no se dibujan. La sustitución no promete reducción de RAM de carga inicial.

## Dónde está

- `noche/arcade/naranjos.gd` monta los dos lotes y los desmonta restaurando visibilidad previa.
- `noche/arcade/arbol_original.gdshader` recorta los sprites de almez/jacaranda a partir del atlas existente.
- `tools/prueba_arcade_naranjos.gd` auditoría de conteo, coste de geometría, colisiones y reinicio.

## Cómo comprobarlo

`Godot --headless --path . --script res://tools/prueba_arcade_naranjos.gd`. Se ejecutó el mapa real Arcade en un checkout temporal de macOS Apple M3, Godot 4.7.2. Los 20 modelos restantes representaban 16.908 triángulos; el lote los sustituye por 40 (−99,76% de geometría de esas especies). En total, los 67 árboles visibles son 134 triángulos distribuidos en dos lotes. La prueba comprueba ocultación de mallas, incendios existentes, colisión y restauración en reinicio. Captura visual Metal Forward+ en la Plaza de la Constitución confirma el atlas original recuperado y árboles distinguibles; medición de FPS en Steam Deck pendiente. El conteo geométrico no equivale por sí solo a una mejora determinada en FPS.

## Al integrar

Cambio exclusivo del gestor Arcade. No se altera `centro.tscn`, escenas de árbol, geometría de Historia ni la preparación de luces, mapa, colisiones y alcorques. Sin dependencia nueva. Pendiente valoración visual humana y medición real en los equipos objetivo.
