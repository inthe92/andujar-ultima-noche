# Arcade · animación completa de muerte y cenizas

**Rama:** `arcade/ultima-resaca`.

## Qué cambia y por qué
El usuario detectó que las criaturas se quedaban rígidas al morir, sin llegar a las cenizas. El visor previo dependía del temporizador del actor vivo, el borrado en simulación y la continuación de la partida; una elección de mejora o fotogramas largos podían congelar o saltar la presentación.

Ahora la baja real registra una animación visual independiente de 1,70 s. El actor puede desaparecer de la simulación sin destruir su representación. Las cinco criaturas que disponen de dibujos reproducen todas sus fases originales de muerte, incluyendo caída, combustión y cenizas. Las voladoras bajan hasta el suelo. Para los infectados antiguos sin hoja específica, se anima la caída de su silueta existente y se convierte en cenizas propias, sin duplicar restos rígidos.

## Dónde está
`noche/arcade/demonios.gd` gestiona el lote visual; `director.gd` registra la baja, `noche/arena.gd` avanza las muertes en el render y `noche/noche.gd` evita volver a pintar el actor muerto. `noche/impactos.gd` mantiene los efectos breves de impacto y evita generar un segundo cadáver.

## Cómo comprobarlo
`tools/prueba_arcade_muertes.gd`: dispara de verdad contra cada una de las cinco criaturas y un infectado antiguo, retira el actor de la simulación, pausa las mejoras e inspecciona el sprite que muestra cada fase. Valida la ceniza persistente, 36 muertes simultáneas y exactamente 16 cenizas tras asentarse. Headless y Metal sin fallos. Las comprobaciones de roster y límite de actores siguen presentes.

## Al integrar
Sin cambios de daño, oleadas, créditos, experiencia, disparos ni controles de escritorio. Las muertes visuales reutilizan un máximo de 36 Sprite3D, y se retienen como máximo 16 cenizas antiguas; suelo calculado una sola vez por baja. Sólo Arcade, no toca la rama original de terror.
