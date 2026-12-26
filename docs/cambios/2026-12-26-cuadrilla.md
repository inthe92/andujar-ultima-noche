# La cuadrilla de La Subida: Tonelero, Carretero y Jabalí

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián pidió demonios diferentes que den variedad en La Subida, que fastidien pero no maten a la primera. Ha hecho las láminas.

- **Tonelero:** se queda lejos y tira barriles, unas veces por el aire y otras rodando. Si le disparas cuando lo levanta, le revienta en las manos.
- **Carretero:** lleva una rueda de escudo que para casi todo de frente. Se le hace daño por la espalda, cuando ataca o rompiéndosela; sin rueda corre más. De lejos avisa y embiste con ella.
- **Jabalí:** sale del monte, escarba, enciende huellas de pezuña en brasa por donde va a pasar y cruza (el Carretero, la rodada de su rueda). De lado no te da. Si choca con el murete se queda atontado y recibe más daño. A los demonios que pilla también los daña.
- **Trepador y Trepador Mayor:** ya tienen carrera, amenaza, zarpazo, dolor y muerte propios en el suelo.
- Salen con cuentagotas: hay un número fijo por oleada, tres a la vez como mucho y nunca dos embistiendo juntos. Desde la tercera oleada algunos salen mayores: más grandes, azules y con más vida.

## Dónde está

- `noche/arcade/cuadrilla.gd` (nuevo): quién sale, embestidas, rueda y barril en las manos.
- `rodantes.gd`: `lanzar()`, el barril con dirección propia.
- `demonios.gd`: fichas, poses del Carretero sin rueda (`*_solo`) y muerte en el muro del Trepador.
- Enganches cortos en `director.gd`, `partida.gd`, `resaca.gd`, `arena.gd`, `cuesta.gd` y `carretas_rivales.gd`. Voz, fragmentos e inglés, en sus tablas.
- `noche/arcade/recursos_propios/`: recortes de `tonelero`, `carretero`, `jabali` y `trepador/SUELO_*`.

## Cómo comprobarlo

- `tools/prueba_arcade_subida.gd`: cada ataque quieto y esquivando, los puntos débiles y el reparto por oleada.
- `python3 tools/taller/taller.py captura cuadrilla`.
- Falta que lo pruebe Sebastián. No se ha medido rendimiento con tarjeta gráfica ni probado en cooperativo con dos aparatos.

## Al integrar

- Cuántos salen: `CUPO`, `TOPE` y `PARTE`, en `cuadrilla.gd`. Vida y golpe, en `demonios.gd`.
- El Tonelero sólo tiene dibujos de frente: se ve igual desde cualquier lado hasta que llegue su lámina de vistas.
- Único dibujo retocado: el golpe del Carretero sin rueda es el suyo con la rueda borrada.
