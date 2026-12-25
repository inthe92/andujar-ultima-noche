# Lluvias de balas en los jefes

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Los jefes sólo lanzaban abanicos sueltos y se ganaban disparando casi quieto. Ahora, entre golpe y golpe, sueltan figuras de balas lentas con hueco, al estilo de los bullet hell: hay que moverse, saltar o rodar sin dejar de disparar.

- Un aro se cierra sobre el pecho del jefe; cuando llega, dispara. Dura 0,85 s y ninguna bala sale antes.
- Cuatro clases, con color y silueta propios: naranja (se esquiva), morada (te sigue 1,5 s), azul (se rompe a tiros) y roja (onda baja que se salta). La primera vez de cada una se explica en pantalla.
- Figuras: anillo, flor, espiral, abanico, chorro, muro con hueco y cerco. Cada leyenda y cada gran jefe tiene tres fases propias. Los jefes ALFA comparten tres libros sencillos y las olas 1 y 2 sólo usan la figura fácil.
- En las dos primeras fases el jefe se planta para soltarlas; en la última lo hace andando y atacando. Las parejas se turnan.
- Tumbar a un jefe borra sus balas y da puntos.
- Rodar atraviesa balas y disparos durante todo el giro (0,32 s) y vuelve en 0,85 s en vez de 1,2. Los golpes cuerpo a cuerpo conservan su margen de 0,16 s.
- Pasar rozando mantiene la racha y cada diez roces dan media caja de munición, o armadura si no hace falta. Romper azules cuenta como roce.
- Flechas del color de la bala avisan de lo que llega por fuera de la vista.
- En móvil no se podía rodar: doble toque en la palanca. En teclado, X rueda hacia donde corres; Z y C siguen igual.

## Dónde está

- `noche/arcade/infierno_balas.gd` · turno del jefe, vuelo, choque, roce y dibujo. No usa `sim.bolts`, que conserva su tope de 16.
- `noche/arcade/recetas_jefes.gd` · sólo datos: aquí se ajusta la dificultad de cada jefe.
- `noche/arcade/infierno_balas.gdshader` · balas, manchas del suelo y aro en un lote de `MultiMesh`, sin mezclas.
- Enganches en `director.gd`, `partida.gd` (`canta`, `step_bolts`, disparo), `resaca.gd`, `arena.gd`, `hud.gd`, `tactil.gd` y `haptica_deck.gd`.

## Cómo comprobarlo

1. Llega a cualquier jefe. Quieto recibes daño; moviéndote por los huecos, no.
2. `tools/prueba_arcade_infierno.gd` juega todas las figuras con un piloto que decide cada cuarto de segundo y las compara con quedarse quieto; comprueba además aviso, paredes, salto, giro, roce, relevo y tope. Acepta `--parte=0|1|2` para repartirla.
3. Capturas reales en apaisado (Vulkan) y vertical (OpenGL).

El piloto demuestra que cada figura tiene salida, no lo difícil que resulta a una persona: eso queda por ajustar jugando. Los FPS en una Steam Deck real no se han medido.

## Al integrar

No cambia el formato de guardado. Historia no usa nada de esto.
