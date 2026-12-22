# Centro histórico de Andújar

[Cómo jugar en Windows y macOS](../README.md#iniciar-el-juego)

Se sale de la plaza de la Constitución mirando hacia Correos. Al frente se cruza bajo el arco, a la izquierda se puede rodear el edificio. Ambas rutas desembocan en la plaza de España. San Miguel queda en el lado este y el Ayuntamiento cierra el sur. A espaldas del jugador, la calle peatonal conecta con Ollerías. La manzana de Hoyo, Valenciana y Truco permite volver a la plaza por los jardines. Las tres campanas están junto a la ermita, junto a Caldereros y en Valenciana. Se puede llegar a ellas en cualquier orden. La extracción está frente a la ofrenda.

## Cómo se trazó

La captura marcada por el usuario fija el alcance. El plano orienta el norte hacia arriba. Hay diez cierres de juego, visibles en rojo en el mapa y como rejas durante la partida. Se conservan las bocacalles de Juego Pelotas, Caldereros, Guadalupe y Argentina hasta sus cortes. También se limita el recorrido por el norte de Ollerías, Hoyo y Truco. Se interpretó el final sureste de la línea de Ollerías como un cierre justo después de Caldereros. El sur de España queda fuera del recorte, así que se completó el frente municipal con cierres provisionales en Feria y San Miguel.

- Se simplificaron las alineaciones exteriores de las parcelas del [Catastro INSPIRE](https://www.catastro.hacienda.gob.es/webinspire/), Dirección General del Catastro, municipio 23005, archivo `A.ES.SDGC.BU.23005.buildingpart.gml`. Se usaron los contornos y el atributo `numberOfFloorsAboveGround`. El número de plantas varía dentro de una misma finca.
- Se contrastaron las manzanas con [ortofotografía PNOA del IGN](https://www.ign.es/wms-inspire/pnoa-ma?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=OI.OrthoimageCoverage&STYLES=&CRS=EPSG:25830&BBOX=407410,4210390,407660,4210690&WIDTH=1250&HEIGHT=1500&FORMAT=image/jpeg), ejes y nombres © [colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright) bajo ODbL, [plano del Ayuntamiento](https://www.andujar.es/fileadmin/pdfs/te_interesa/encuesta_plaza_espana.pdf#page=2) y [catálogo municipal](https://www.andujar.es/fileadmin/pdfs/urbanismo/pgou/catalogo/fichas-catalogo.pdf#page=77).
- Para las plazas se compararon panorámicas de distintas épocas en Google Maps y Street View con las [fotografías de la peatonalización](https://vialterra.com/proyecto/humanizacion-y-peatonalizacion-de-la-plaza-de-espana-plaza-de-la-constitucion-de-andujar/). En los pavimentos, plantaciones y surtidores se dio prioridad a las imágenes de la reforma. Fotografías, ortofotos y mapas se usaron solo como referencia.

| Zona | Panorámica de contraste | Decisión en el juego |
| --- | --- | --- |
| Constitución | [Hacia el arco](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0377346,-4.0539975&heading=215&pitch=4&fov=90) y [hacia Ollerías](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0377893,-4.0539300&heading=38&pitch=4&fov=90) | Suelo reticulado, alcorques y paños de césped. El arco tiene unos 6,8 m de luz y 10,5 m de fondo en el modelo. |
| España | [Ayuntamiento](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0371822,-4.0542859&heading=190&pitch=4&fov=90) y [vuelta hacia Correos](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0372095,-4.0542635&heading=6&pitch=4&fov=90) | Frente municipal de unos 40 m de ancho y 18 m de alto, ofrenda de romería y dos bandas de surtidores. |
| [San Miguel](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0370563,-4.0542613&heading=88&pitch=4&fov=90) | Vista desde la plaza hacia el este | Portada de unos 28 m de ancho. Torre en el extremo norte, silueta de hasta 30 m. Jardines hacia Truco. |
| Ollerías | [Ermita](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0388065,-4.0540585&heading=200&pitch=4&fov=90), [tramo comercial](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0384142,-4.0535857&heading=137&pitch=4&fov=90) y [Caldereros](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=38.0378708,-4.0528828&heading=313&pitch=4&fov=90) | Cambio gradual de dirección, ermita al oeste, frente de San Juan de Dios al otro lado, comercios y viviendas de varias alturas. |

**Precisión pendiente.** Las medidas son del modelo. Las cornisas residenciales se estimaron a partir del número de plantas, unos 3,3–3,5 m por planta, con ajustes visuales. Los hitos tienen alturas aproximadas por proporción. No hay levantamiento topográfico ni interiores. El suelo es plano. No se consiguió una panorámica útil de Hoyo, Valenciana, Truco ni de la esquina exacta de BBVA. Allí quedan por confirmar portales, comercios, colores, balcones y vegetación. Los rótulos son orientativos. Los ocho módulos de fachada se repiten y no reproducen cada finca. Árboles, bancos, fuentes y luminarias se distribuyeron visualmente. Hay que confirmar sus posiciones individuales y los tres cierres interpretados. El fuego, las rejas y los objetos de combate son ficticios.

## Edición en Godot 4.7.2

1. Abrir [centro.tscn](../noche/centro.tscn) en el editor 3D. Seleccionar un marcador bajo Centro y pulsar F para centrar la vista. La vista previa se construye al abrir la escena.
2. En Perimetro, Correos y Hoyo_Valenciana_Truco, cada Marker3D inicia un tramo que termina en el siguiente hermano. El último cierra el anillo. X y Z son la esquina en metros, Y es la altura de referencia del tramo. Los metadatos `tipo` y `rotulo` eligen la fachada y la placa. Conservar los dos tramos `paso` que definen el túnel. Las fachadas especiales usan las dimensiones del arco y la torre.
3. Seleccionar Centro y pulsar **Actualizar vista 3D** en el inspector. Guardar y ejecutar con F6. La geometría provisional no se serializa. El juego y la vista previa leen los mismos marcadores.
4. El origen en ETRS89 / UTM 30N (EPSG 25830) es E 407515, N 4210552. Una unidad equivale a un metro. Para una coordenada completa, X = E − 407515 y Z = 4210552 − N. Las tablas en [centro.gd](../noche/centro.gd) usan E − 407000 y N − 4210000 antes de convertir mediante `place`. Allí se editan rótulos del HUD, inicios y horda. Los suelos, arcos y detalles de fachadas se ajustan en [arquitectura.gd](../noche/arquitectura.gd).
5. Las 11 [escenas con colisión](../noche/atrezzo/README.md) se pueden colocar en una carpeta nueva bajo Centro. Usa `./Jugar.command --headless --script res://tools/prueba_barreras.gd` para comprobarlas en una copia temporal. Las fachadas, rejas, troncos y postes bloquean el paso y las líneas de tiro. Los bancos, surtidores, fuego y copas son decorativos. A* se reconstruye al iniciar el mapa. Para ampliar el área hay que revisar BOUNDS, el muestreo de navegación, la cobertura de suelo y luz, las etiquetas del plano y los límites de red. El paquete actual admite coordenadas locales de −128 a algo menos de 128 m por eje. Ampliar la codificación antes de superar ese rango.

## Mover un objeto sin desplazar el resto

Abrir **noche/centro.tscn**. En el árbol de la escena, desplegar **Centro → Farolas** y seleccionar **Farola_01**. Pulsar **F** para centrarla y **W** para trasladarla. Arrastrar el control del plano XZ o cambiar las coordenadas de Posición en el inspector. Dejar Y en cero para apoyar la base en el pavimento. El sprite se mueve al instante. Guardar y pulsar F6. Las luces, los obstáculos y la navegación se reconstruyen al iniciar. Para recalcular la iluminación de la vista previa, seleccionar Centro y pulsar **Actualizar vista 3D**.

Cada una de las 120 piezas es una instancia de [una escena de objeto](../noche/objetos/) con un Sprite3D en la raíz. Cada sprite muestra un recorte plano de un atlas, con el pivote en la base. El dibujo gira sobre el eje vertical para mirar a la cámara. La ofrenda permanece orientada hacia la plaza, paralela a la fachada. Los suelos, las fachadas, las rejas de cierre y el túnel conservan la geometría del nivel.

| Carpeta | Piezas iniciales | Uso |
| --- | ---: | --- |
| Arbolado | 36 | Tres naranjos y tres árboles de sombra distintos. El tronco bloquea el paso. |
| Farolas | 18 | El pie determina la posición de la luz y el poste bloquea el paso. |
| Bancos | 10 | Banco de madera y hierro. |
| Fuentes | 2 | Pila y chorros con destellos de agua. |
| Surtidores | 8 | Cada surtidor del suelo se mueve por separado. |
| Hogueras | 29 | Sprite animado con iluminación en su entorno. |
| Suministros | 12 | El metadato `clase` identifica botiquín, cartuchos o chaleco. |
| Campanas | 4 | Conservar las cuatro. El metadato `objetivo` del 0 al 2 indica las tres campanas y el 3 marca la salida. |
| Ayuntamiento | 1 | Ofrenda floral. |

Para repetir un banco o árbol, duplicar la instancia y mover la copia en su carpeta. Para cambiar el tamaño de una sola pieza, ajustar su propiedad Pixel Size. La textura es común. Editar el PNG o la escena de origen afecta a todas sus instancias. Los puntos de recogida y las campanas se leen de la escena guardada en cada equipo. En cooperativo hay que usar la misma revisión de la escena.

## Pruebas

Todos los participantes de una partida de escritorio tienen que seleccionar el mismo mapa. Usar `--centro --host` y `--centro --join=IP` después del separador `--` de Godot. Las pruebas con un anfitrión y tres clientes locales comprueban sincronización básica en un mismo equipo.

```sh
./Jugar.command -- --centro
./Jugar.command -- --centro --visita
./Jugar.command --headless --script res://tools/prueba_centro.gd
sh tools/cuatro.sh --centro
./Jugar.command --audio-driver Dummy -- --centro --review
./Jugar.command --audio-driver Dummy --script res://tools/plano_centro.gd
```

La prueba recorre los objetivos con entradas de movimiento y disparo, comprueba los cortes, el paso central, las posiciones y la réplica de red. El modo de revisión escribe quince capturas en `revision/`. El plano se genera desde los polígonos, con etiquetas ubicadas manualmente.

## Arte de fachadas

[Atlas original](../andujar/atlas/centro.png) generado con ImageGen. [Relieve](../andujar/materiales/centro_relieve.png) preparado con `tools/preparar_fachadas.py`. Se reutilizan las texturas del juego para Correos, el Palacio, San Miguel y la ermita. La instrucción de generación del atlas fue la siguiente.

```text
Create a production texture atlas for a detailed retro Spanish horror FPS. Hand painted late-1990s high detail pixel art with crisp weathered masonry, elaborate wrought iron balconies, fine stone details, chipped plaster, earthy amber patina and dark recessed windows. Flat warm natural daylight albedo. Strict orthographic front view, straight elevation, no perspective. Wide 3:2 canvas containing exactly TWO ROWS of FOUR rectangular architectural TEXTURES each, a perfect regular 4-column × 2-row GRID. Each panel represents a facade patch 1.33 times taller than wide, from sidewalk level to cornice (no sidewalk, no roofs, no sky, no people no trees no lettering no street scene). Texture each entire cell edge to edge, wall continues to cell edges on all sides. ZERO padding, absolutely no borders or gaps. Make individual window patterns legible in a game. Place 3 evenly spaced window axes across each facade.
TOP LEFT: Andalusian traditional town centre warm ivory white plaster 3 storeys with brown wooden French doors, 3 ornate small iron balconies per floor, red flowerpots, a dark paneled wood door with cut stone surround. TOP second: 4 storeys of Spanish ochre red stucco with white trimmed shuttered balconies and ground floor boutique glass store with blank dark shop sign and window mannequins. TOP third: a 1970s Spanish city apartment building 4 storeys beige limestone clad with continuous concrete balconies with dark green retractable awnings, commercial ground floor dark polished granite and glass doors. TOP RIGHT: 4 storey white plaster apartment balconies with decorative wrought iron and ochre mouldings, blue and cream striped shop awning on ground level and large glass shop windows.
BOTTOM LEFT: old school, cream and salmon colored historic institutional building with 3 storeys, deep burgundy shutters, long iron balcony on second storey, ground floor three round stone arches with black shade inside. BOTTOM second: 2-storey historic Andalusian convent, flat white stucco with terracotta stonework: monumental dark brown timber double doors under tall round stone arch with keystone and triangular classical pediment, a single small circular oculus above, spare barred windows. BOTTOM third: 3-storey 1970s Spanish civic telephone exchange, red brick and very long dark ribbon windows with concrete lintels, simple entrance. BOTTOM RIGHT: Victorian Andalusian 3 storeys stone townhouse cafe, ornate projecting enclosed wooden bay window painted dark green, ground floor with red striped awning and dark mullioned cafe windows. No signage. These are eight flat repeating game wall textures packed tight on a SINGLE sheet without a single empty pixel.
```

## Atlas de objetos

Las escenas de objeto comparten los atlas de [arbolado](../andujar/atlas/arbolado_centro.png) y [mobiliario y suministros](../andujar/atlas/objetos_centro.png). Conservan la transparencia generada por ImageGen. [El material de juego](../noche/objeto.gdshader) aplica la luz de la calle, hace brillar los faroles, anima el agua e identifica las campanas por color. En el editor se ve el recorte original con la misma escala y pivote.

### Instrucción del arbolado

```text
Create an original transparent-background production SPRITE SHEET for a Spanish survival horror retro FPS. Landscape. These are isolated billboard assets seen from eye level, front-on, like a luxurious hand-pixelled late 90s PC shooter. Razor crisp pixel art, hand placed clusters, deep near-black ink edging, dithered dramatic detail, tactile materials, jewel-like amber highlights from upper left and cold moonlit teal rim lights from right, deep wine violet shadows. Excellent silhouette readability when downscaled. No scene, no lettering, no icons or frames, no floor or ground plane, no drop shadows, no fog, no auras. Each object completely visible with transparent space all around. Professional game assets. STRICT regular 3 column by 2 row grid with SIX different mature trees from the streets of Andalusia. One complete tree per equal cell centered at the bottom of its cell, spacing and margins with plenty of empty air between silhouettes. Realistic tree proportions with the complete trunk from pavement level to crown. Absolutely no visible soil, planters or grass. TOP ROW three different Mediterranean orange trees pruned for pedestrian streets, full leafy spheres with gaps, studded with small ripe bright oranges. Left a stout gnarled trunk with a dark green mushroom crown, center an elegant forked trunk, slightly tall oval lime green crown, right shorter irregular layered broad canopy with warm amber highlights. BOTTOM ROW three larger deciduous shade trees of southern Spain. Left: spreading plane tree with twisting mottled pale bark, dense clusters of green leaves. Middle: taller jacaranda tree with twisting wood, airy purple flower sprays among green leaves. Right: large asymmetrical old hackberry with forked trunk, mossy green canopy lobes picked out in luminous yellow, tangled small boughs. Trees all in leaf. Trunk clear and straight for lower third of each sprite, crown fills upper two thirds.
```

### Instrucción de mobiliario y suministros

```text
Create an original transparent-background production SPRITE SHEET for a Spanish survival horror retro FPS. Landscape. These are isolated billboard assets seen from eye level, front-on, like a luxurious hand-pixelled late 90s PC shooter. Razor crisp pixel art, hand placed clusters, deep near-black ink edging, dithered dramatic detail, tactile materials, jewel-like amber highlights from upper left and cold moonlit teal rim lights from right, deep wine violet shadows. Excellent silhouette readability when downscaled. No scene, no lettering, no icons or frames, no floor or ground plane, no drop shadows, no fog, no auras. Each object completely visible with transparent space all around. Professional game assets. Wide 2:1 atlas, strict grid EXACTLY FOUR columns by TWO rows of equal square cells, one object per cell. Eight distinct objects, each a full well-spaced cutout, no overlaps, no touching. Each sprite front view, straight on. FIRST ROW: 1. Tall elegant traditional Spanish THREE-lantern streetlight, dark ornate cast iron filigree post with touches of verdigris, fluted shaft, stone foot, three glowing honey gold lamps with glass panels and tall peaked finials, main central lantern higher, symmetrical two side arms, full height from foot to finials. 2. Wide low round limestone fountain of an Andalusian town square, low carved octagonal basin, weathered stone blocks, blue and white azulejo trim, electric turquoise pool with a vigorous vertical jet and several silver sparkling arcs of water fed by a small central pedestal. 3. An antique Spanish public park bench with curved black ornate cast iron arms and legs, slats of reddish worn wood seat and slatted backrest, visible highlights, front view. 4. A single narrow vertical vivid blue and silver sparkling water plume shooting up from a tiny flat circular flush brass jet in the pavement and falling in droplets, no pool. SECOND ROW: 1. One large ornate golden bronze church bell with raised decorative relief border and visible clapper, hanging from a small iron ring without support. 2. Distinctive red and ivory field first aid satchel with a bold white plus on red, brown straps with metal buckles. 3. Open olive military ammo case with visible red and gold shotgun shells, yellow hazard stripes. 4. Heavy midnight blue tactical armor vest with vivid cyan trim plates and dark webbing. No text. All objects centred in their own cell, including narrow lamp and jet.
```

## Residuos del suelo

Selecciona el único nodo Residuos en `noche/centro.tscn`. En el inspector, Densidad ajusta el porcentaje visible de las 49.808 piezas. El valor inicial es 15. Un valor de 100 recupera todos los detalles en el editor. En partida se dibujan en una única MultiMesh y desaparecen progresivamente entre 11 y 14 metros. El búfer se actualiza al cambiar de celda de 4 metros. Las mesas y objetos que coloques después en el Centro seguirán siendo individuales.

La conversión inicial se hizo con `tools/agrupar_residuos.py` sobre una copia de la escena sin agrupar. No hace falta repetirla. Para verificar la carga ejecuta `./Jugar.command --script res://tools/prueba_residuos.gd`.

## Población del Centro

Al iniciar la partida, `noche/fauna.gd` busca patrullas y ambulancias visibles del grupo `vehiculo_centro` y la ofrenda en `Ayuntamiento/Ofrenda`. Puedes mover esas instancias en Godot. Las posiciones se recalculan sobre la zona navegable conectada a la salida del jugador. Los enemigos conservan sus patrullas y pueden alejarse al combatir.

`CROWD` y `NESTS` contienen los puntos de referencia X/Z de los civiles y las palomas. Los doce civiles son ambientales, sin daño ni bloqueo, simulados en cada cliente dentro de 38 metros. Las cinco palomas son enemigos sincronizados. La visita sin combate sigue vacía. Para jugar en red, todos deben usar la misma versión por la nueva codificación de la fase de animación.

Prueba con `./Jugar.command --headless --script res://tools/prueba_fauna.gd`. Sin `--headless` guarda una captura en `revision/huida38.png`.

## Helicópteros y sonido ambiental

En el Centro, dos helicópteros cruzan la plaza al comenzar y vuelven cada 31–49 segundos desde otras direcciones. Son elementos ambientales locales, sin daño ni colisión. En cooperativo cada cliente calcula sus pasadas y sonidos. El rotor cambia de tono según su movimiento respecto a la cámara.

En `noche/ambiente/asedio.gd` se reutilizan seis emisores espaciales. La hoguera y la patrulla más cercanas determinan el origen del fuego y la sirena. El tumulto y las detonaciones se oyen desde distintas direcciones, con intervalos variables. La pausa y el plano detienen el ambiente.

Las seis grabaciones de Freesound se obtuvieron bajo CC0. Los enlaces de origen y autores figuran en [los créditos](creditos.md). Las versiones del juego son mono Ogg Vorbis a 24 kHz, con niveles ajustados, fundidos y bucles de fuego y rotor.

Prueba con `./Jugar.command --script res://tools/prueba_asedio.gd`. Guarda la vista inicial en `revision/aire39.png`.

## Plaza de España

Para abrir la plaza en visita libre usa `./Jugar.command -- --centro --visita --espana`.

En `noche/centro.tscn`, abre `Centro/PlazaEspana` para editar ambas terrazas, las papeleras y los dos accidentes. Mirando hacia el Ayuntamiento, las mesas quedan en los soportales de la derecha y dejan libre el acceso central al colegio Capitán Cortés. Las fotos orientan la composición. El espacio ocupado por las mesas es aproximado y los accidentes son ficticios.

Los naranjos y farolas con sufijo Plaza permanecen en Arbolado y Farolas para usar las colisiones del Centro. RestosPlaza agrupa los vasos, tercios y papeles adicionales en un MultiMesh con densidad ajustable y descarte por distancia.

### Puestos editables de Historia

En `centro.tscn` abre `Centro/Enemigos`. `Prologo` y `PrimerTestimonio` agrupan los marcadores de los dos eventos actuales. Selecciona un marcador y pulsa F: su modelo de referencia es visible solo en el editor. Cambia las propiedades en el Inspector; utiliza `Posición exacta` para un punto deliberado sobre terreno transitable, o conserva la búsqueda de espacio seguro alrededor del puesto. Al duplicar uno, revisa el tipo y el evento. Si no depende de un coche o de la ofrenda, deja la referencia vacía y la condición en `Ninguno`. El jefe y las modalidades anteriores conservan sus propios sistemas.
