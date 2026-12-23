## Qué cambia y por qué

Cada demonio normal y jefe aparece acompañado por el círculo de fuego de ocho dibujos originales de Sebastián. Se dibuja sobre el suelo bajo el punto exacto de nacimiento, permanece allí mientras el demonio se mueve y se extingue en 1,36 segundos. La animación conserva el surgimiento, pentagrama incandescente, máximo de llama y brasas finales. No afecta al momento de aparición, movimiento, colisiones, daño, créditos, puntuación ni contador de enemigos.

## Dónde está

- `noche/arcade/recursos_propios/pentagrama_spawn.png`: 8 recortes nativos RGBA de 256×416, atlas 1024×832 (~3,25 MiB decodificado), sin ampliar o transformar los dibujos salvo quitar el fondo.
- `tools/extraer_pentagrama.gd`: extracción reproducible desde `fuentes/pentagrama-spawn.jpg`, fuente original privada ignorada.
- `noche/arcade/pentagrama.gd` y shader contiguo: único MultiMesh de 24 instancias con animación alfa y plano fijo al suelo, sin colisiones ni luces.
- `noche/arcade/director.gd` introduce sólo el aviso visual en la aparición natural; `noche/arena.gd` monta, limpia y dibuja el lote.
- `tools/prueba_arcade_pentagrama.gd` prueba el comportamiento real.

## Cómo comprobarlo

```sh
godot --headless --path . --editor --import
godot --headless --path . --script tools/prueba_arcade_pentagrama.gd -- --centro --arcade --solo
godot --rendering-method gl_compatibility --path . --script tools/prueba_arcade_pentagrama.gd -- --centro --arcade --solo
```

Godot 4.7.2, Mac M3: sin fallos tanto headless como Compatibility. Capturas del spawn en Ollerías y en la iglesia verifican el plano de fuego bajo los pies de los demonios. No se ha medido el iPhone físico.

## Al integrar

Reimportar el atlas y shader al crear el PCK. No incluir la hoja privada. Se usa una única textura/lote de quads, cap 24 y reemplazo de los círculos más antiguos en picos extremos. No hay partículas, focos, sombras dinámicas ni nodos por enemigo, ni rastro acumulado. La visita de San Miguel mantiene la pausa de simulación, y la misa final elimina los círculos exteriores al cambiar de nivel. La Historia no ejecuta el director ni estos efectos.
