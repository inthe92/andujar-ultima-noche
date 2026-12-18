# Centro histórico de Andújar

[Jugar](https://andujar-ultima-noche.inthee123.chatgpt.site/?centro&v=centro29) · [Visita libre](https://andujar-ultima-noche.inthee123.chatgpt.site/?centro&visita&v=centro29) · [Plano PNG](https://andujar-ultima-noche.inthee123.chatgpt.site/plano-centro.png)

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
2. En Perimetro, Correos y Hoyo_Valenciana_Truco, cada Marker3D inicia un tramo que termina en el siguiente hermano. El último cierra el anillo. X y Z son la esquina en metros, Y es la altura de referencia del tramo. Los metadatos `tipo` y `rotulo` eligen la fachada y la placa. Conservar los dos tramos `paso` que definen el túnel. Las fachadas especiales usan las dimensiones del arco y la torre. En Arbolado, Y indica la altura de la copa. En Campanas, los tres primeros puntos son objetivos y el cuarto es la salida.
3. Seleccionar Centro y pulsar **Actualizar vista 3D** en el inspector. Guardar y ejecutar con F6. La geometría provisional no se serializa. El juego y la vista previa leen los mismos marcadores.
4. El origen en ETRS89 / UTM 30N (EPSG 25830) es E 407515, N 4210552. Una unidad equivale a un metro. Para una coordenada completa, X = E − 407515 y Z = 4210552 − N. Las tablas en [centro.gd](../noche/centro.gd) usan E − 407000 y N − 4210000 antes de convertir mediante `place`. Allí se editan rótulos del HUD, hogueras, inicios, horda, suministros, bancos y farolas. Los suelos, fuentes, arcos y detalles se ajustan en [arquitectura.gd](../noche/arquitectura.gd).
5. Las fachadas, rejas, troncos y postes bloquean el paso y las líneas de tiro. Los bancos, surtidores, fuego y copas son decorativos. A* se reconstruye al iniciar el mapa. Para ampliar el área hay que revisar BOUNDS, el muestreo de navegación, la cobertura de suelo y luz, las etiquetas del plano y los límites de red. El paquete actual admite coordenadas locales de −128 a algo menos de 128 m por eje. Ampliar la codificación antes de superar ese rango.

## Pruebas y publicación

La web es individual. Todos los participantes de una partida de escritorio tienen que seleccionar el mismo mapa. Usar `--centro --host` y `--centro --join=IP` después del separador `--` de Godot. Las pruebas con un anfitrión y tres clientes locales comprueban sincronización básica en un mismo equipo.

```sh
./Jugar.command -- --centro
./Jugar.command -- --centro --visita
./Jugar.command --headless --script res://tools/prueba_centro.gd
sh tools/cuatro.sh --centro
./Jugar.command --audio-driver Dummy -- --centro --review
./Jugar.command --audio-driver Dummy --script res://tools/plano_centro.gd
python3 tools/exportar.py
```

La prueba recorre los objetivos con entradas de movimiento y disparo, comprueba los cortes, el paso central, las posiciones y la réplica de red. El modo de revisión escribe once capturas en `revision/`. El plano se genera desde los polígonos, con etiquetas ubicadas manualmente. Exportar después de generarlo para incluirlo en la web.

## Arte de fachadas

[Atlas original](../andujar/atlas/centro.png) generado con ImageGen. [Relieve](../andujar/materiales/centro_relieve.png) preparado con `tools/preparar_fachadas.py`. Se reutilizan las texturas del juego para Correos, el Palacio, San Miguel y la ermita. La instrucción de generación del atlas fue la siguiente.

```text
Create a production texture atlas for a detailed retro Spanish horror FPS. Hand painted late-1990s high detail pixel art with crisp weathered masonry, elaborate wrought iron balconies, fine stone details, chipped plaster, earthy amber patina and dark recessed windows. Flat warm natural daylight albedo. Strict orthographic front view, straight elevation, no perspective. Wide 3:2 canvas containing exactly TWO ROWS of FOUR rectangular architectural TEXTURES each, a perfect regular 4-column × 2-row GRID. Each panel represents a facade patch 1.33 times taller than wide, from sidewalk level to cornice (no sidewalk, no roofs, no sky, no people no trees no lettering no street scene). Texture each entire cell edge to edge, wall continues to cell edges on all sides. ZERO padding, absolutely no borders or gaps. Make individual window patterns legible in a game. Place 3 evenly spaced window axes across each facade.
TOP LEFT: Andalusian traditional town centre warm ivory white plaster 3 storeys with brown wooden French doors, 3 ornate small iron balconies per floor, red flowerpots, a dark paneled wood door with cut stone surround. TOP second: 4 storeys of Spanish ochre red stucco with white trimmed shuttered balconies and ground floor boutique glass store with blank dark shop sign and window mannequins. TOP third: a 1970s Spanish city apartment building 4 storeys beige limestone clad with continuous concrete balconies with dark green retractable awnings, commercial ground floor dark polished granite and glass doors. TOP RIGHT: 4 storey white plaster apartment balconies with decorative wrought iron and ochre mouldings, blue and cream striped shop awning on ground level and large glass shop windows.
BOTTOM LEFT: old school, cream and salmon colored historic institutional building with 3 storeys, deep burgundy shutters, long iron balcony on second storey, ground floor three round stone arches with black shade inside. BOTTOM second: 2-storey historic Andalusian convent, flat white stucco with terracotta stonework: monumental dark brown timber double doors under tall round stone arch with keystone and triangular classical pediment, a single small circular oculus above, spare barred windows. BOTTOM third: 3-storey 1970s Spanish civic telephone exchange, red brick and very long dark ribbon windows with concrete lintels, simple entrance. BOTTOM RIGHT: Victorian Andalusian 3 storeys stone townhouse cafe, ornate projecting enclosed wooden bay window painted dark green, ground floor with red striped awning and dark mullioned cafe windows. No signage. These are eight flat repeating game wall textures packed tight on a SINGLE sheet without a single empty pixel.
```
