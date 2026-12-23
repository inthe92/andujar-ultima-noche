# Manos y equipo 3D de primera persona

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La representación normal de primera persona deja de componer imágenes planas en el HUD. Se emplean mallas de baja densidad, manos con palma y dedos articulados, mangas, materiales procedurales de 32 × 32 y superficies facetadas, en consonancia con la estética PS1 de Mountains. Pistola, escopeta, fusil, herramientas de campo y mechero poseen geometrías independientes. La luz de relleno afecta exclusivamente a la capa de equipo, de manera que no modifica la atmósfera ambiental. La cámara aplica respiración, movimiento por marcha y deriva al mirar, con poses visuales de intercambio, retroceso y recarga según los estados de juego existentes. Se representa también el cabezal roto de la desbrozadora ocultando su pieza móvil. Los modelos son ilustraciones ficticias simplificadas; no son representaciones de mecanismos reales funcionales.

## Dónde está

- `noche/viewmodel/modelos.gd`: recursos geométricos y materiales procedurales, poses anatómicas y destellos volumétricos estilizados.
- `noche/viewmodel/vista.gd`: nodo `VistaArmas3D`, hijo de la cámara; animación y visibilidad según estado, incluida la ocultación al abrir mapa, menús y otras vistas.
- `noche/noche.gd`: carga y montaje de la vista, conserva el método histórico de dibujo únicamente como vía de respaldo si no se instancia el nodo. Los contadores y mensajes de HUD se conservan.
- `tools/prueba_vista_armas_3d.gd`: prueba reproducible en la escena real del centro. Emula entradas, verifica nodos y captura fotogramas si hay interfaz gráfica.

## Cómo comprobarlo

Abrir Historia, adquirir la pistola y probar los controles existentes de disparo, recarga y cambio de arma. Observar las manos cuando se gira la cámara, se anda o se abre el mapa. El arma debe esconderse durante menús y otras vistas, con los contadores aún visibles donde corresponda.

Prueba automatizada: `Godot --headless --path . --script res://tools/prueba_vista_armas_3d.gd -- --centro --solo --historia`. También puede repetirse sin `--headless` para comprobar los fotogramas. Ejecutada en Godot 4.7.2 macOS Apple Silicon Forward+; cuatro iteraciones renderizadas y la prueba headless terminaron con cero fallos. Las capturas son de la escena real Ollerías, no ilustraciones. La iteración final reduce el brillo de piel y ruido del metal, suaviza la unión visual de falanges con volúmenes superpuestos, acerca la mano de apoyo al agarre y recupera la representación de cabezal roto. Las manos todavía son estilizadas: se recomienda valoración humana de la pose y proporción antes de fijar la estética definitiva. No se ha medido el rendimiento en Steam Deck ni probado una sesión cooperativa real entre dos equipos. La vista no incluye aún un sistema específico de separación contra muros, ni todas las partículas 2D cosméticas antiguas.

## Al integrar

La vista se alimenta de los estados que ya existen en el juego. No modifica inventario, reglas de combate, paquetes, nodos editables del mapa ni persistencia. Puede integrarse junto a cambios de equilibrio, pero revisar `noche/noche.gd` por coincidencias. Las mallas son construidas por código y no dependen de FBX/GLB externos.
