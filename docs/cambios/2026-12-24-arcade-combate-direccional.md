# Combate direccional y decisiones de supervivencia
## Qué cambia y por qué
Sólo criaturas propias con ocho direcciones; jefes resistentes con dos derribos temporales y un tercero que exige remate con motosierra o desbrozadora. Si faltan ambas se deja una desbrozadora alcanzable. La pistola se reserva para el principio y la emergencia; armas con papeles distintos, multiplicadores por criatura y apertura. Semiautomáticas sin cortar ciclos, recortada con dos cartuchos y recarga íntegra; fusil automático. Munición adaptada a armas poseídas, déficit y potencia. Sin curaciones gratuitas por racha/oleada/jefe: motosierra suelta botiquines si faltan, desbrozadora barre grupos y cada cuarta baja garantiza munición si hace falta. Se conservan botiquines y secretos del mapa. Daño entrante crece moderadamente.
## Dónde está
`noche/arcade/{director,demonios,resaca,botin_municion,brutal_acciones,hud,paleta,cohetes,vista_brutal}.gd`, `noche/armas.gd`, `noche/partida.gd`, `noche/noche.gd`.
## Cómo comprobarlo
`tools/prueba_arcade_{jefes_direccionales,balance_armas,ciclo_disparo,supervivencia,municion,olas}.gd`: simulan apariciones, ciclos de disparo, derrota real del jefe, recuperación, recompensas físicas y muerte del jugador.
## Al integrar
Sólo Arcade. No se toca Historia ni se amplía el atlas. Las cifras de equilibrio son una primera iteración; comprobar sensaciones en el iPhone durante una partida completa.
