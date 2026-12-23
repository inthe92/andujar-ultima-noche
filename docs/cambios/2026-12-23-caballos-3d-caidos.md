# Caballos caídos 3D de las calles

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Se sustituyen ocho sprites giratorios de caballo tordo/castaño por dos mallas tridimensionales de estilo low-poly, acostadas, con cuatro extremidades, cascos, cabeza y hocico, orejas, crines, cola y bridas reales. Mantienen las mantas de romería azul y granate con bordado y flecos dorados. Pelaje con moteado y material iluminado por el mapa nocturno, sombras de contacto y luces cercanas. Las ocho instancias siguen siendo editables en sus escenas originales. Se ajustan los giros y se desplazan tres cuerpos menos de 1,5 m para evitar atravesar vehículos, postes o troncos; no se mueven coches, NPC ni manchas del suelo. Se mantiene la anterior condición de atrezzo sin nuevo bloqueo de navegación.

## Dónde está

- noche/atrezzo/Restos/CaballoCastano.tscn, CaballoTordo.tscn, CaballoCastano3D.res, CaballoTordo3D.res, caballo.gdshader.
- tools/modelar_caballos.gd: fuente generadora de las mallas (4646 y 4058 triángulos).
- noche/centro.tscn, noche/objetos.gd y noche/ambiente/luces_cercanas.gd: instancias y luz.
- tools/prueba_caballos_3d.gd.

## Cómo comprobarlo

Godot 4.7.2 macOS Forward+ Metal: ocho mallas reales (cuatro de cada pelaje), 3,25 × 1,57 × 0,90 m aproximadamente, apoyadas en suelo, muestreo de volumen sin obstrucciones en las ocho ubicaciones, cero fallos. Capturas del mapa y de estudio. Pendiente valoración visual y prueba física Steam Deck.

## Al integrar

Conservar los identificadores de instancias y los recursos antiguos del atlas, que siguen usados por otros objetos. No publicado/exportado.
