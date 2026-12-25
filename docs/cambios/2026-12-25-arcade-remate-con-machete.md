# Remate con machete

## Qué cambia y por qué
En la web y en el móvil el remate era la patada corriente estirada a 1,28 s, y el demonio caía como en cualquier baja. Ahora es una ejecución:

- **Machete propio**, dibujado a juego con las manos del juego: agarra, alza, taja y sacude la hoja. Una de cada tres veces es una patada.
- **El demonio se rompe** en trozos de su propio dibujo: partido por la mitad, hecho trizas o lanzado hacia atrás hasta reventar. Los jefes conservan su muerte dibujada.
- **El golpe pesa**: la vista busca a la víctima y se le echa encima, se clava 75 ms al conectar, tiembla, y un rótulo cae a plomo.
- **Más corto**: 0,95 s en vez de 1,28 s. El golpe llega a los 0,30 s.
- La lámina de la **armadura en las manos** se retira del proyecto.

Daño, cura, puntos y fases de jefe no cambian. El mundo sigue quieto durante el remate y se puede saltar igual.

## Dónde está
`noche/arcade/ejecucion.gd` y `.gdshader` (cámara, despiece, rótulo), `vista_brutal.gd` (`dibujar_remate`), `brutal_acciones.gd` (duración y contacto) y láminas en `recursos_propios/armas/accion_remate`.

## Cómo comprobarlo
`tools/prueba_arcade_ejecucion.gd`. También cambian `prueba_arcade_acciones_fpp`, `prueba_remate_tercera`, `prueba_remate_input_real` y `prueba_arcade_remate_sincronia`, que daban por buenos los tiempos y dibujos anteriores.

Pendiente: oírlo y probarlo en un teléfono.

## Al integrar
Sólo Arcade individual. Los antebrazos se prolongan unos píxeles por los lados para que no se vea el corte de la lámina; ninguna pose es inventada.
