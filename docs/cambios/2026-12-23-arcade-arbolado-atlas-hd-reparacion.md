# Reparación de árboles tras ampliar el atlas
## Qué cambia y por qué
El atlas HD pasó de 384×896 a 576×1344, pero el gestor calculaba las familias dividiendo la altura por la celda lógica de 224 píxeles. Deducía seis filas en lugar de cuatro; las UV cortaban los troncos, mezclaban copas y fases. El shader recibe ahora cuatro filas, separadas del tamaño lógico del quad. Si falta o no coincide el atlas, se conservan los modelos existentes.
## Dónde está
`noche/arcade/naranjos.gd`; `tools/prueba_arcade_naranjos.gd`.
## Cómo comprobarlo
La prueba del mapa comprueba 47 árboles, dimensión 576×1344, cuatro filas, tamaño lógico inalterado y seis fases de ambas especies. Comprobar también capturas reales en Compatibility.
## Al integrar
Sin hojas nuevas, luces, coste de render ni cambios de colisiones; el atlas HD se conserva.
