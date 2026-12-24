# Restos blancos de fondo
## Qué cambia y por qué
Se inspeccionaron 531 sprites/atlas propios, identificando 13 poses con residuos de papel blanco en huecos de la ballesta, costillas, contornos y humo. Se limpió localmente el matte blanco con alfa, conservando dimensiones, anclas y brillo cálido de los fogonazos. No se toca el arte fuera de las regiones detectadas.
## Dónde está
Ballesta (recobra, reposo2, destello), Cantora, Cofrade de la maza, Cofrade, Romera y Caballo: exclusivamente PNG propios en `noche/arcade/recursos_propios`.
## Cómo comprobarlo
Comparar sobre fondo oscuro y las poses en el juego, comprobar la secuencia de ballesta y la muerte/cenizas de los enemigos. El manifiesto de dimensiones original permanece intacto.
## Al integrar
Sin nuevas texturas ni costes de render, no se cambian mecánicas ni los tamaños.
