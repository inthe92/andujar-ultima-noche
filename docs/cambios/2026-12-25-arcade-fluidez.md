# Movimiento fluido y diez demonios que por fin andan

## Qué cambia y por qué

**Movimiento entre pasos.** La simulación avanza a 60 pasos por segundo. En pantallas de 90, 120 o 144 Hz, demonios y cámara se movían unas imágenes sí y otras no. En la Deck solo se suavizaba la cámara, así que los demonios temblaban respecto a ella. Ahora cámara, demonios, sombras, proyectiles, cohetes y petardos se dibujan entre el paso anterior y el actual. Lo que se ve va como mucho un paso (17 ms) por detrás.

**Marcha.** Diez demonios tienen un único dibujo de marcha y se deslizaban. El shader mueve ahora ese mismo dibujo:

- Borracha, Cofrade de la maza, Tamborilero, Puntero, Herrero y Portador levantan una pierna y luego la otra; de perfil abren y cierran la zancada.
- Nazareno y Mayordomo balancean la túnica.
- La Virgen mueve sus patas por turnos.
- La Cantora bate las alas.

No hay dibujos nuevos ni mezcla de imágenes: solo cambia qué píxel del original se ve en cada punto. La zancada pasa a depender de la altura de cada uno.

**Giros.** Un demonio en la frontera entre dos vistas ya no parpadea entre ambas. Si no te ve, mira hacia donde anda.

No cambian choques, puntería, daño, velocidad ni oleadas.

## Dónde está

- `noche/arcade/suavizado.gd`; `medir_tramo` y `update_view` en `noche/arena.gd`.
- `noche/arcade/marcha.gdshaderinc`; tabla `PORTE` en `noche/arcade/demonios.gd`.
- Rumbo sin objetivo a la vista: `noche/partida.gd`.

## Cómo comprobarlo

1. Suite `arcade_fluidez`: regularidad a 90, 120 y 144 Hz, marcha de los diez, vistas y rumbos.
2. En pantalla: camina de lado mirando a un demonio cercano y déjate perseguir por un Portador.
3. Pendiente: verlo en un móvil y una Deck reales.

## Al integrar

Si un demonio recibe su ciclo de marcha dibujado, basta con añadir los fotogramas: con más de uno, el shader deja de actuar sobre él. Todo lo que se dibuje pegado a un demonio debe usar `Suave.punto(e)`, no `e.p`.
