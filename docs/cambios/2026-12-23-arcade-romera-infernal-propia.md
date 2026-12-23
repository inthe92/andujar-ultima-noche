# Romera Infernal propia a partir de las dos últimas hojas de Sebastián

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se prepara una criatura propia sin depender de sprites prestados de monstruos. La segunda pareja de hojas entregada por el usuario, ambas 1536×2048, tiene estilo artístico coherente y poses nuevas, por lo que sustituye tanto marcha como acciones. Se conservan localmente también las dos primeras hojas Gemini originales (1728×2304 y 2304×1728). Los recortes medidos por celdas y las pequeñas máscaras de solapes aíslan cada figura, eliminando el blanco exterior y los huecos sin perder el corazón del fogonazo. Se reduce a píxel retro nítido y se anclan eje corporal y suelo independientemente de la anchura del arma o abanico. La altura de referencia es 117 px.

La ficha contiene 52 PNG únicos: 32 fotogramas de marcha (4 fases × 8 vistas), 10 dibujos de ataque (5 fases × 2 vistas reales), 3 poses de impacto, 1 reposo y 6 fotogramas de muerte (impacto, rodillas, caída, cuerpo, quemado y cenizas). Las fases de ataque son subir arma, apuntar, fogonazo, retroceso y recuperar. La vista lateral se refleja para el lado contrario; vistas traseras de ataque o impactos laterales/posteriores conservan la orientación correspondiente de marcha en lugar de girar el personaje al frente o inventar dibujos. La secuencia de muerte finaliza en brasas con humo. Se mantienen los fotogramas a escala corporal consistente entre las dos hojas.

## Dónde está
`noche/arcade/recursos_propios/romera/`, `romera.json` y `tools/importar_romera_infernal.py`. Las dos últimas hojas bajo `recursos_propios/fuentes/romera-marcha-v2.jpg` y `romera-acciones-v2.jpg`, más las dos primeras hojas originales conservadas allí, son fuentes locales excluidas de importación/exportación con `.gdignore` y no se distribuyen en el juego. Regeneración: `python3 tools/importar_romera_infernal.py` (Pillow si está instalado; en macOS usa sips y un lector BMP integrado si no lo está).

## Cómo comprobarlo
Validar la ficha y los 52 PNG; inspeccionar `/tmp/romera-infernal-qa.png` y `/tmp/romera-infernal-acciones-qa.png` generados sobre fondo oscuro. La inspección confirma que el fondo blanco se ha retirado, se mantienen las llamas y fogonazos y los pies se conservan anclados; las fases de caída cambian realmente de pose sin artefactos de celdas contiguas. Pruebas posteriores de integración en Godot y oleadas a cargo de la integración del director.

## Al integrar
Se suministran solamente recursos propios: JSON y PNG relativos al directorio `recursos_propios`. No se añade ni modifica ningún sprite del mod, Freedoom ni del proyecto de terror original.
