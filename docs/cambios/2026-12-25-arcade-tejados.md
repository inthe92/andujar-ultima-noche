# Tejados, propulsores y mar de lava

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

La ciudad del Arcade tenía un solo nivel: la calle. Ahora los 65 edificios tienen cubierta transitable. Nueve propulsores azules suben desde la calle y treinta tablas unen azoteas vecinas. Los impulsos de suelo que ya existían usan la placa naranja. Fuera de la ciudad, donde antes no había nada, se ve un mar de lava.

## Dónde está

- `noche/arcade/tejados.gd` levanta cubiertas, pretiles, tablas y subidas, y añade sus nodos al nivel. `tejados.gdshader` las pinta.
- `noche/arcade/mar_lava.gd` y `mar_lava.gdshader`: el horizonte.
- `noche/arcade/impulsos.gd`, `impulso.gdshader` y `chorro_subida.gdshader`: placas y chorros.
- `noche/arcade/recursos_propios/propulsores.png` sale de `tools/importar_plataformas.py` con las dos láminas suministradas por Sebastián.
- Enlaces en `noche/centro.gd`, `noche/arquitectura.gd`, `noche/arena.gd` y `noche/arcade/director.gd`. Los demonios aparecen también en la azotea cuando el jugador está arriba.

## Cómo comprobarlo

1. En la Plaza de España, pisa una placa azul. Debe dejarte en la azotea, y las tablas llevar a las vecinas.
2. `tools/prueba_arcade_tejados.gd` comprueba cubiertas, tablas, subidas, caídas y aparición de demonios. `prueba_arcade_horda_equivalente` conoce ya las dos alturas.
3. Capturas del motor en apaisado y vertical, con renderizado por software. Pendiente: medir en iPhone y Android reales.

## Al integrar

No cambia `noche/centro.tscn` ni el formato de guardado. Un edificio nuevo recibe cubierta al montar la calle.
