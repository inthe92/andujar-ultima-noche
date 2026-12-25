# Las armas pesan al cambiar de pose

## Qué cambia y por qué

Cada arma tiene pocas poses y pasaba de una a otra en seco. Ahora, al cambiar de pose, entra baja y sube a su sitio en una décima de segundo. El disparo golpea más cuanto mayor es el arma: 1,3 % del alto de pantalla en el fusil y 5 % en la doble.

La desbrozadora vibra al ralentí. Tenía dos poses de reposo y solo usaba una.

No cambian cadencia, daño, mira ni retroceso de cámara. No hay dibujos nuevos ni fundidos. Sierra, desbrozadora, puños y acciones no llevan golpe añadido porque ya son un movimiento continuo.

La lista de poses que hay que dibujar está en `docs/arcade-sprites-pendientes.md`.

## Dónde está

`noche/arcade/vista_brutal.gd`: `asiento`, `ASIENTO` y `GOLPE`.

## Cómo comprobarlo

1. Suite `arcade_armas_fluidas`: seis armas de fuego y dos máquinas.
2. En pantalla: dispara la escopeta y la doble, y recarga el fusil.

## Al integrar

Con más poses por arma, baja `GOLPE` y el `.012` del resto de cambios: harán menos falta.
