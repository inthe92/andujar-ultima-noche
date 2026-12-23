# Plátanos de sombra animados en el mismo lote de arbolado

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Se incorpora la nueva hoja original de seis estados del plátano de sombra. Se sustituyen visualmente los cinco modelos de familia 3 por sus sprites de árbol sano, comienzo de incendio, llama media, incendio total, ramas calcinadas y tocón. Se mantiene la altura y ancho de cada modelo del mapa, su ancla, variación en espejo, colisión y alcorque. Las etiquetas impresas en el pie de la hoja se excluyen antes del recorte, sin halo blanco.

El atlas `NaranjoIncendio.png` pasa a 384 × 896: dos especies, doce cuadros, con el mismo gestor y **un solo MultiMesh** de 47 árboles (42 naranjos y cinco plátanos) y un máximo de seis incendios simultáneos. No se añaden luces, humo volumétrico ni partículas.

## Dónde está

- `tools/extraer_naranjo_incendio.gd` y `noche/arcade/recursos_propios/NaranjoIncendio.png`.
- `noche/arcade/naranjos.gd` y `noche/arcade/naranjo_incendio.gdshader`: índice de especie por instancia.
- `tools/prueba_arcade_naranjos.gd`: prueba real de las dos familias.

## Cómo comprobarlo

Godot 4.7.2 headless con el mapa real: 47 árboles en el mismo lote; ambas familias pasan el pulso real y las cinco etapas de incendio, límite de seis activos en total, conservación de geometría de tránsito y reinicio; cero fallos.

## Al integrar

Sólo Arcade. Los demás árboles se mantienen 3D, y la escena editable y el survival horror anterior permanecen intactos. Se debe importar de nuevo el PNG ampliado para exportación nativa o web.
