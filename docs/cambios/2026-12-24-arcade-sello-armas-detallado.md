# Sello ritual de recogida detallado
## Qué cambia y por qué
El pentagrama sencillo se sustituye por la cuarta pose de aparición original, con runas y fuego, usando UV directas del atlas compartido y matiz rojo. No se duplica textura ni se añade ninguna luz dinámica. La columna sigue siendo fina y semitransparente; se apagan ambos elementos al recoger el arma.
## Dónde está
`noche/arcade/pickups.gd`; `pentagrama_spawn.png` ya existía y se reutiliza sin modificarlo.
## Cómo comprobarlo
`tools/prueba_arcade_pickups.gd` comprueba el atlas compartido y el ciclo de los siete marcadores.
## Al integrar
Solo Arcade. Compatible con el diseño ligero existente y sin nuevos recursos.
