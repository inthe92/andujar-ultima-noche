# Alineación de los halos de los vehículos

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Los halos delanteros y pilotos traseros se calculaban a partir del tamaño de la colisión, con una altura común de 67 cm. Por ello aparecían debajo o fuera de los cristales dibujados. Las ambulancias también tienen la orientación del modelo invertida respecto a los otros coches: el antiguo cálculo confundía el frontal y la trasera.

Cada modelo tiene ahora cuatro marcadores 3D editables bajo Modelo/Faros, situados mediante interpolación de las UV de los cristales del atlas frentes.png sobre los triángulos reales de la carrocería. Se desplazan 1,8 cm hacia fuera para evitar el z-fighting. Su normal local identifica la cara del vehículo, por lo que respetan la rotación, escala y orientación reales. La ambulancia siniestrada tiene el faro roto apagado y el otro atenuado. La emisión es cálida delante y roja detrás, con halo más compacto. También se corrige la luz indirecta de los faros sobre el pavimento según la dirección de cada marcador.

## Dónde está

- `noche/atrezzo/Vehiculos/CocheRojo.tscn`, `CochePolicia.tscn`, `Furgoneta.tscn`, `Ambulancia112.tscn` y `AmbulanciaSiniestrada.tscn`: Modelo/Faros.
- `noche/ambiente/dispersion.gd`: usa posición y normal mundial de cada faro, oclusión (excluye la propia caja de colisión, no el resto del escenario), color y potencia.
- `noche/arquitectura.gd`: rebote sobre el suelo basado en los mismos marcadores delanteros.
- `tools/prueba_faros_vehiculos.gd`: comprueba los 36 vehículos del mapa, 5 tipos, orientación, altura, bombilla rota y posición exacta del halo en ejecución gráfica.

## Cómo comprobarlo

Ejecutar Centro en visita libre y mirar la furgoneta y la parte trasera de la ambulancia en Ollerías: el brillo debe nacer dentro de los cristales, no del parachoques. Verificado en Godot 4.7.2, Forward+ Metal, Mac M3, cero fallos en prueba_faros_vehiculos; también cero fallos headless en prueba_luz_humedad y prueba_vehiculos_historia. La prueba gráfica compara las transformaciones del MultiMesh con los marcadores y revisa capturas reales.

## Al integrar

Sin cambiar modelos GLB, colisiones, posiciones, rutas ni guardados. centro.tscn permanece idéntico. El último commit remoto conocido antes de esta edición es f8743b8. Los cambios se mantienen locales hasta la siguiente subida autorizada.
