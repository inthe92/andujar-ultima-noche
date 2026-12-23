# Mayor definición de objetos, arbolado y armas de suelo

## Qué cambia y por qué
Se recuperan muestras reales de las láminas originales sin ampliar los PNG previos. Armas recogibles: celdas 128→256, ocho vistas intactas y escala de 99–100 % de la hoja. Objetos/munición/reliquias: 128→192. Barriles animados: 256→384. Arbolado animado: 128×224→192×336 por celda. Se preservan proporciones, anclas, atlas, fases y tamaños en el mundo. Los iconos pequeños conservan su región nativa, sin inventar detalle. Coste RGBA adicional aproximado de estos cuatro atlas: 16–18 MiB, sin ampliar piscinas ni crear nodos nuevos.

## Dónde está
`tools/importar_armas_suelo_giro.py`, `tools/importar_atrezzo_hd.py`, `tools/extraer_naranjo_incendio.gd`; `noche/arcade/recursos_propios` y tests de recogibles/objetos. Se mantienen los mismos recortes originales y hojas privadas.

## Cómo comprobarlo
Importar PNG y ejecutar pruebas de pickups, objetos, arbolado y rendimiento. Verificar atlas exportados rendereando escena real. QA en `/tmp/arcade-armas-giro-qa.png`, `/tmp/arcade-objetos-hd-qa.png`, `/tmp/arcade-barriles-hd-qa.png` y `/tmp/arbolado-incendio-preview.png`.

## Al integrar
No cambiar resolución interna, simulación ni estética de fuego pixelado. Las láminas de origen no se publican. Los sprites cuyo original es pequeño no ganan detalle mediante ampliación artificial. Medición móvil física pendiente.
