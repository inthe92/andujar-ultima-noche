# Los voladores caen al morir y el botín llega al suelo

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

- **Cuerpos.** La copia que dibuja la muerte conservaba la posición del paso anterior. Si la pantalla no iba justa a 60, el suavizado la dibujaba entre esa altura y el suelo, para siempre: una paloma podía quedarse a más de un metro. Ahora cae acelerando y se queda abajo.
- **Botín y premios.** Nacían a la altura del enemigo y nadie los bajaba. Ahora saltan un poco, caen, botan y se quedan en el suelo.
- **Encima de coches, bancos o bolardos.** Cuerpo y botín caen al lado, en un sitio libre. Los bordillos, peldaños y azoteas se respetan.
- Al continuar una partida guardada, lo que estuviera en el aire termina de caer. El formato del guardado no cambia.

## Dónde está

- `noche/arcade/caida.gd`: dónde aterriza algo y cómo cae.
- `noche/arcade/demonios.gd`, `botin_municion.gd`, `brutal_acciones.gd` y `checkpoint.gd` lo usan.

## Cómo comprobarlo

1. Desde la oleada 3, mata palomas en vuelo: el cuerpo y la caja acaban en el suelo.
2. `tools/prueba_arcade_caida.gd` mata a cada volador con el dibujo a medio paso. Con el código anterior falla.
3. Pasan todas las suites en Linux y se ha comprobado con capturas del motor. Pendiente: móvil real.

## Al integrar

Sin cambios de controles, dependencias ni guardados.
