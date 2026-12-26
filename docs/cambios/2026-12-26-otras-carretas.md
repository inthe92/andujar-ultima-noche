# La Subida: nadie se sube a la carreta y te persiguen otras

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián probó la carreta: los demonios se subían encima mientras conducía. Pidió enemigos adaptados, «tipo otras carretas», y mirar referentes de shooters de vehículos.

**Nadie se sube**

- La tarima es sólo para quien juega. A cualquier demonio que se meta se le echa a un lado, también a los que caen saltando y a los jefes.
- Si la carreta va andando, además lo atropella: ya no sólo por delante, también con las ruedas y los costados.
- Sin nadie a las riendas, los de delante la siguen parando, como antes.

**Otras carretas**

- Es la carreta de romería de la lámina de Sebastián, puesta en volumen, quemada y con un demonio en el pescante. Tira de ella el Corcel del Infierno, que ya tenía sus ocho direcciones. La tuya es fría y verde; las otras, de brasa.
- Salen de la lava, por detrás. Se te ponen al lado, se abren un poco y se encienden (0,8 s de aviso) y embisten de costado. El golpe daña la carreta y la desplaza.
- Desde la segunda oleada, alguna se adelanta y dispara desde delante.
- Se las para de cuatro maneras: con el cañón, dándoles de costado (el doble si las pillas embistiendo), estampándolas contra peñas y muretes o tirándolas al barranco.
- El toldo se quema según pierden vida. Si no caben por un lado, frenan y esperan detrás. Atropellan a los suyos.
- Son 3, 4, 5 y 6 por oleada, con 1, 2, 3 y 3 a la vez, y cuentan dentro de la horda. En la barra del camino salen como marcas rojas.
- A pie bajan menos demonios (`GENTIO` de 1,3 a 0,95).

**La Subida, abierta a todos**

- Sebastián dio el visto bueno. El tercer cartel deja de decir «Próximamente» y pone «En pruebas»: se entra sin ningún enlace especial. Sigue sin guardarse, sin contar para abrir el Santuario y fuera del cooperativo.
- `?pruebas` sigue abriendo también el Santuario.

**Grietas de lava (los demás mapas)**

- De vez en cuando una grieta nacía con el centro pegado a un bordillo o a una pared: se comprobaban los brazos, pero no el medio. Venía de antes. La prueba además daba por tapado lo que está en los tejados, encima de la grieta.

**De dónde sale la idea**

- Mad Max: el golpe de costado es el que más daña, y se tira a los demás por los barrancos.
- Halo: a los de a pie se les atropella; el peligro son los otros vehículos.
- Dark Future: cada perseguidor tiene su sitio alrededor de ti, así no se amontonan.
- Road Rash: la carretera también pelea.

## Dónde está

- `noche/arcade/carretas_rivales.gd` y `.gdshader`: simulación y dibujo de las otras carretas.
- `noche/arcade/carreta.gd`: `apartar`, y las rivales colgadas de la carreta.
- `noche/partida.gd`: quien lleva `carro` se mueve desde ese módulo.
- `noche/arcade/mapas.gd` y `grietas.gd`.
- `noche/arcade/director.gd`, `brutal_acciones.gd`, `luces_nativas.gd`, `subida.gd`: enganches. No se recolocan como rezagadas ni se rematan a mano.

## Cómo comprobarlo

- `tools/prueba_arcade_subida.gd`: diez demonios encima durante siete segundos sin que suba ninguno, atropello de lado, aviso y embestida, cañón contra el carro, caída al barranco, disparo, cupo por oleada y dibujo.
- En el menú de mapas, «La Subida».
- `tools/prueba_arcade_grietas.gd`, varias veces: reparte al azar.
- Medido con un piloto automático: con puntería perfecta acaba el tramo en unos cuatro minutos y medio; con puntería torpe y reculando le alcanza la lava en la tercera oleada. Falta la opinión de quien juega.

## Al integrar

- Sólo afecta a los mapas con `via`; en los demás no hay carreta ni rivales.
- `carreta.montar` recibe ahora también los demonios, para dibujar el corcel.
