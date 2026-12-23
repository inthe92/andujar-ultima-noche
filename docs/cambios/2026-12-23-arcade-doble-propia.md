# Escopeta doble propia (arte original de Sebastián)

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
La hoja PNG de 640×360 aportada en el chat contiene ocho dibujos reales. Se extraen con alfa y posiciones de la misma lona lógica 320×168 de las demás armas. El aumento relativo 1,344× usa nearest-neighbor para que la miniatura no pierda más definición. Se limpian puntos aislados de la compresión y se conserva el núcleo luminoso del fogonazo dentro de su perímetro pintado, sin recuperar el papel blanco exterior.

Estados: reposo, destello, retroceso, recobra, abre, inserta, cierra, lista. Su secuencia visual de recarga incluye las posiciones presentes en el dibujo; no se generan poses inéditas.

## Dónde está
`noche/arcade/recursos_propios/armas/doble/`, alias `doble` en `armas_propias.json`, extractor `tools/importar_armas_propias.py`. La fuente se conserva en `recursos_propios/fuentes/arma-doble.png` (material original excluido de Git y exportación).

## Cómo comprobarlo
Regenerar con `python3 tools/importar_armas_propias.py --only doble`, con el original local. QA de la lona oscura: `/tmp/arma-doble-qa.png`. Se verificaron los CRC de los 42 PNG totales, las referencias de estados y los límites de la lona, y que los cuatro sets anteriores mantienen exactamente sus entradas del manifiesto.

## Al integrar
Es exclusivamente un cambio artístico de ficción y no altera ninguna mecánica. Mantener el proyecto de terror original intacto. Los otros 34 sprites no se regeneran.
