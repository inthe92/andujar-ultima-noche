# Salida en la Plaza de España, señales de armas y barriles útiles

## Qué cambia y por qué
- **Se empieza en la Plaza de España**, un espacio abierto donde se entiende el juego de un vistazo. Las armas se reparten según su ronda, de la plaza hacia Ollerías; la escopeta queda a la vista.
- **Vuelven el pentagrama y la columna bajo las armas.** Se habían ocultado en las selladas, que al empezar son todas. Ahora la sellada se ve tenue y la disponible, encendida y alta. La columna queda detrás del arma, no la tapa.
- **Guía en pantalla** hacia el arma disponible más cercana que no lleves, con los metros. Se calla con jefe vivo, en el mapa y en San Miguel.
- **Los barriles no pisan armas, objetos ni plataformas.** Cinco rodean la plaza y tres guardan sus salidas. Al acabar cada oleada, los enteros que queden lejos pasan a tu zona, fuera de la vista. Los que explotaron no vuelven.

## Dónde está
`noche/arcade/director.gd` (`natal`), `pickups.gd`, `hud.gd` (`guia_arma`), `brutal_acciones.gd` (`sitio_barril`, `acercar_barriles`) y `checkpoint.gd`.

## Cómo comprobarlo
`prueba_arcade_arena_inicio.gd`, `prueba_arcade_pickups.gd`, `prueba_arcade_sellos.gd`, `prueba_arcade_acciones.gd` y las dos de `checkpoint`.

## Al integrar
El guardado reconoce cada arma por su tipo aunque haya cambiado de sitio, y los barriles por su posición guardada, así que una partida anterior se puede continuar.
