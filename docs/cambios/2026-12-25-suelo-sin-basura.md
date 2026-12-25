# Suelo sin basura

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

En Arcade el suelo estaba sembrado de botellas, latas, vasos y papeles. Ensuciaban las texturas nuevas y competían con las balas, la munición y las marcas del suelo. Se retiran por petición de Seba. La sangre, las alcantarillas, los rituales y los recogibles siguen igual.

## Dónde está

- `noche/arcade/limpieza.gd` · retira los lotes `residuos` y `restos_plaza` antes de construir la ciudad.
- `noche/arquitectura.gd` · no crea los papeles del viento en Arcade.

## Cómo comprobarlo

1. Empieza una partida Arcade y mira el suelo de la plaza: no quedan botellas ni papeles.
2. `tools/prueba_decoracion_2d.gd` lo comprueba. Capturas de antes y después en cinco puntos (OpenGL).

## Al integrar

Historia conserva su basura: la escena no se toca. No afecta a guardados.
