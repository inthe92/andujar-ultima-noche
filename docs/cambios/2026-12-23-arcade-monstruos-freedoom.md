# Ocho especies de monstruos libres para Arcade

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se añade una biblioteca gráfica de monstruos BSD de Freedoom 0.13.0, para que la edición distribuible conserve la variedad y las animaciones de combate incluso sin un PK3 privado. Ocho especies equivalentes: Poseído, Artrópodo Ígneo, Larva Carmesí, Escopetero Corrupto, Orbe Tentacular, Espectro Mecánico, Coloso Blindado y Titán Aracnoide. Se conservan las mecánicas, roles, progresión hasta ola 20, jefes finales, enemigos propios y presupuestos de actores/proyectiles/cadáveres.

La carga en escritorio da prioridad a `recursos_brutal` si el usuario dispone de todas las especies en su archivo local; web y cualquier instalación sin el archivo privado utilizan `recursos_freedoom`. El argumento de prueba `--freedoom` fuerza la variante libre sin renombrar ni retirar archivos privados. Las imágenes versionadas son texturas importables de Godot y se cargan mediante `ResourceLoader`, por lo que están disponibles como recursos remapeados en el PCK. El JSON se lee mediante `FileAccess` con ruta `res://`. Las claves de caché incluyen origen para impedir cruzar ambos conjuntos.

## Dónde está
`noche/arcade/demonios.gd`, `noche/arcade/director.gd`, `noche/arcade/recursos_freedoom/monstruos.json`, ocho carpetas bajo `monstruos/`, `tools/importar_monstruos_freedoom.py`, `tools/prueba_arcade_demonios.gd` y `tools/prueba_arcade_arsenal.gd`. Los 402 PNG se reproducen con `python3 tools/importar_monstruos_freedoom.py /ruta/freedoom2.wad` desde el WAD oficial de la versión 0.13.0: paleta PLAYPAL, transparencia, offsets originales y cuatro estados de animación, sin dependencias externas.

## Cómo comprobarlo
Ejecutar pruebas de demonios y arsenal con `--centro --arcade --solo --freedoom`, y de forma normal para comprobar que la prioridad local sigue funcionando. En Godot 4.7.2, copia de prueba sin carpeta privada, las pruebas de demonios headless y Metal y de arsenal headless: cero fallos, 402 texturas cargadas, ocho especies visibles, animaciones en varias direcciones y estados, ataques reales, 20 jefes únicos como finales de ola (1205,75 s de ejecución ideal). El conjunto gráfico pesa aproximadamente 1,8 MB en disco antes de importar. La licencia/atribución de los sprites libres corresponde al archivo COPYING de Freedoom incluido con los recursos.

## Al integrar
No se incluyen los archivos del mod privado ni su código, ni los WAD enteros. El terror original no cambia. El filtro de exportación web debe incluir `monstruos.json` y la licencia junto con el resto de los recursos libres, excluyendo `recursos_brutal/`.
