# Restaurar sprites originales de todo el arbolado Arcade

Estado: En revisión
Responsable: Sebastián / colaborador de implementación
Rama: arcade/ultima-resaca
Archivos: noche/arcade/naranjos.gd, noche/arcade/arbol_original.gdshader, tools/prueba_arcade_naranjos.gd

## Objetivo

47 árboles ya se dibujaban en 2D y 20 pendientes conservaban malla visible. Volver a sus sprites propios originales exclusivamente en Arcade, con colisiones, anclajes y animaciones de incendio existentes intactos. Dos lotes MultiMesh de 67 quads, sin luces ni sombras dinámicas.

## Entrega

Prueba real de mapa Godot 4.7.2. 20 mallas originalmente visibles (16.908 tris) pasan a 40 tris; total visible de arbolado 134 tris. Nota: [2026-12-24-arcade-arbolado-2d-original.md](../../cambios/2026-12-24-arcade-arbolado-2d-original.md). Pendiente integrar y medir FPS en Steam Deck.
