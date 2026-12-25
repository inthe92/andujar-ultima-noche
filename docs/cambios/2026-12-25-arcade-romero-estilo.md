# El Romero anda con el mismo estilo con el que ataca

## Qué cambia y por qué

La marcha del Romero venía de otra hoja: píxel duro con contorno negro, cabeza y torso más grandes y la escopeta extendida. Al atacar, sufrir o morir pasaba al acabado pintado del resto de demonios y parecía otro personaje.

- **De frente (vistas 1, 2 y 8, las que casi siempre se ven).** La marcha usa sus propios dibujos de ataque: torso con la escopeta baja y piernas con botas. Cada paso levanta una pierna entera; no hay nada pintado nuevo. Como ya no camina apuntando, se distingue mejor cuándo va a disparar.
- **De lado y de espaldas (3 a 7).** No existe otro dibujo. Se conserva el original sin el contorno negro, con el escalón más suave y el color de sus poses de ataque. La cabeza sigue siendo algo mayor que de frente.

No cambian altura, choques, vida ni velocidad.

## Dónde está

`tools/igualar_marcha_romero.py` genera los 32 PNG `noche/arcade/recursos_propios/romero/R*.png` y actualiza `romero.json`. Parte de los originales guardados en el commit `4fb066b`, así que se puede repetir.

## Cómo comprobarlo

1. `python3 tools/igualar_marcha_romero.py` no debe dejar cambios en Git.
2. Suites `arcade_demonios`, `arcade_ritmo_animacion` y `arcade_gestos`.
3. En la ola 1, mira a un Romero acercarse, disparar y recibir un golpe: debe ser el mismo personaje.

## Al integrar

Reimporta los PNG. Si llega una hoja nueva con las ocho vistas en este estilo, sustituye estos archivos y retira la herramienta.
