# Profundidad de ventanas y escaparates del Centro

**Fecha** · 2026-12-22
**Rama** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

Se catalogan manualmente 132 huecos o estancias compartidas en las cinco láminas de fachada usadas en el Centro: Centro (69), Correos (10), Palacio (41), Capilla (7) y San Miguel (5). Los límites y las carpinterías están en los mapas de ID a resolución original; una tabla RGB sin pérdida conserva las coordenadas exactas. El informe de mallas detecta 1.223 apariciones configuradas, incluidas 312 contraventanas cerradas; el recuento incluye paños compartidos y superficies recortadas, no equivale a viviendas individuales. Cada cristal abierto tiene un interior virtual de tipo apropiado: vivienda (mueble y cortina), oficina (escritorio, monitor y archivador), cafetería (mesas y sillas), comercio (perchero, prendas y mostrador), hueco histórico o vidriera. Las contraventanas conservan su opacidad y reciben sólo sombra de retranqueo. Los arcos, vidrieras y rejas permanecen cerrados al paso. Se elimina la iluminación plana cercana de los bordes para conservarla sólo como detalle lejano.

Las estancias se construyen analíticamente en el shader, sin nuevas mallas, luces reales ni colisiones. Las ventanas altas tienen espacio virtual hasta el suelo y el techo de la habitación. Algunas viviendas iluminadas conservan contraste cálido con la calle fría. El efecto se atenúa entre 19 y 27 m. Conserva fachadas, miradores, toldos, marcos, reflejos, texturas, circulación e Historia.

## Dónde está

- `tools/catalogo_huecos.py` y `docs/memoria/catalogo-huecos-centro.json`: catálogo editable de rectángulos y paños por atlas.
- `andujar/materiales/*_huecos.png` y `*_huecos_datos.png`: mapas generados e importaciones sin pérdida ni mipmaps.
- `noche/fachada.gdshader`, `noche/interiores.gdshaderinc`, `andujar/ciudad.gd`, `noche/ambiente/luces_cercanas.gd`.
- Control común existente: Atmosfera → Cristales → Interiores cristales (0–1, predeterminado .88).
- `tools/prueba_profundidad_urbana.gd`: valida los 132 IDs, límites, materiales y control común y captura dos vistas cercanas de distintos tipos.

## Cómo comprobarlo

Godot 4.7.2 en Mac M3, headless: 132 entradas, 0 fallos; Metal Forward+, partida Visita, 1.223 apariciones detectadas en paños de malla, 0 fallos. Capturas a pie de calle de Ollerías, Valenciana, Constitución, Correos, Plaza de España y San Miguel; también cámaras altas/de inspección a ambos lados de los cristales. Ruta de Historia conserva salida de Ollerías e Inés en su puesto: 39 puntos, 0 fallos. No se ha medido el coste en Steam Deck. Los cinco atlas cubren las fachadas actuales del Centro; otros niveles/atlas no se modifican.

## Al integrar

Sin cambios en escenas, posiciones, partidas, controles o navmesh. Coordinar con modificaciones de ambos equipos en el shader de fachadas y en la memoria. No se ha publicado.
