# Piedras que levitan en el Puente Romano

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

El mapa del Puente gana altura. Hay 31 trozos de puente arrancados que levitan sobre el río y las dos orillas, desde los 3 hasta los 17 metros.

- **Cuatro escaleras** que se suben saltando, con escalones de 1,3 a 1,5 m: del pontón y del azud hasta por encima del tablero, y dos por la alameda. Desde las que llegan a su altura se salta al puente.
- **La Corona**, la más alta y en el centro. Sólo se llega con saltos azules.
- **Cuatro saltos azules** nuevos entre piedras; uno cruza de norte a sur por encima del puente.
- **Tres cofres** en lo alto. La bomba infernal también puede salir en La Corona.
- **La horda sube detrás.** Quien persigue llega al pie, se agacha y salta; en el aire se le puede disparar. También sale de la lava directamente a las piedras. Los jefes no saltan: esperan abajo y atacan de lejos.
- Son sólidas: tapan disparos y vista igual que el tablero.
- Cabecean 6 cm, sólo en el dibujo.

## Dónde está

- `noche/arcade/puente.gd`: tabla `PIEDRAS` (x, z, radio, cota), `enlazar_piedras` y los saltos azules.
- `noche/arcade/puente_obra.gd`: `piedras`, lo que se ve. Son dos mallas para todas.
- `noche/arcade/caldera.gd`: `brincar`, el salto de la horda.
- `noche/partida.gd` (`seek`): quien salta usa la red con brincos y los jefes, la de a pie.

## Cómo comprobarlo

- `tools/prueba_arcade_piedras.gd` (en `tools/equipo.py`) sube las cuatro escaleras a saltos de verdad.
- A mano: Nueva partida, El Puente Romano, y subir desde el pontón.

## Al integrar

- Una piedra no puede ir sobre el tablero ni sobre el pontón: en cada punto hay un segundo piso como mucho.
- Entre dos de una escalera, deja 1,5 m de subida y unos 2 m de hueco como máximo: el salto llega a 1,78 m.
- Lo que se coloca con `Vector2` va al suelo o al puente. Para ponerlo en una piedra, `Vector3(x, z, cota)`.
