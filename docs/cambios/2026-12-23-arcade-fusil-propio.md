# Cuarta arma visual propia: fusil

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se añade el fusil dibujado en la hoja 2048×1152 proporcionada por Sebastián: ocho poses originales de reposo, dos fogonazos, recuperación/humo y recarga. Se recorta el blanco con alfa, conservando el núcleo de los destellos, humo y manos. El tamaño .42 y la línea de los antebrazos son los mismos que el resto de armas propias sobre la lona 320×168. No se modifica la simulación ni se crean dibujos técnicos.

## Dónde está
`noche/arcade/recursos_propios/armas/fusil/`, `armas_propias.json` y `tools/importar_armas_propias.py`. La opción `python3 tools/importar_armas_propias.py --only fusil` extrae únicamente la nueva hoja local ignorada `fuentes/arma-fusil.jpg`; la ejecución sin filtro reconstruye todos los conjuntos disponibles del extractor.

## Cómo comprobarlo
La vista de control `/tmp/arma-fusil-qa.png` contiene las ocho poses con sus offsets definitivos. Inspección visual sobre fondo oscuro y validación de PNG y referencias del manifiesto. El total de armas propias pasa a cuatro conjuntos y 34 fotogramas. Integración del runtime a cargo del visor del Arcade.

## Al integrar
Cambios de presentación exclusivamente, sin alteraciones de sonido, mecánicas ni del juego de terror original.
