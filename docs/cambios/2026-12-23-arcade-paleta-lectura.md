## Qué cambia y por qué

La ciudad de Arcade gana una separación cromática moderada entre escenario y enemigos: pavimento, fachadas y atrezzo reciben una base un 32 % menos saturada y una luz ambiental más fría; los reflejos de fuego sobre la calle y fachadas mantienen el calor local pero con un peso reducido (61 %). Las propias llamas, faroles, luna roja, iconos y HUD no se desaturan. Los monstruos conservan su arte y su silueta, con un tinte cálido ligeramente más luminoso y el jefe diferenciado. El objetivo es que un enemigo se lea sobre la piedra, no volverlo fluorescente ni aclarar toda la noche.

## Dónde está

- `noche/arcade/paleta.gd`: configura materiales y una copia de la atmósfera al montar Arcade; comparte las copias de material con geometría que antes compartía el mismo material.
- `noche/luz.gdshaderinc` y `noche/fachada.gdshader`: uniforme opcional, por defecto neutro, sin muestras adicionales de textura.
- `noche/ambiente/dispersion.gd` y `noche/noche.gd`: activa la paleta sólo en Arcade y ajusta el tinte de enemigos sin crear nuevas instancias.
- `tools/prueba_arcade_paleta.gd`: comparación de antes y después desde la misma Plaza de España con los mismos cinco enemigos, sin alterar sus coordenadas.

## Cómo comprobarlo

```sh
godot --headless --path . --script tools/prueba_arcade_paleta.gd -- --centro --arcade --solo
godot --path . --script tools/prueba_arcade_paleta.gd -- --centro --arcade --solo
godot --rendering-method gl_compatibility --path . --script tools/prueba_arcade_paleta.gd -- --centro --arcade --solo
```

Godot 4.7.2, Mac M3: tres ejecuciones, cero fallos. Capturas del mismo encuadre en Metal y Compatibility muestran suelo y paredes menos rojizos mientras el fuego continúa cálido. Compatibility nativo sin la compensación de brillo de la exportación web queda más oscuro; la compensación web existente se conserva al duplicar la atmósfera. No se ha medido el iPhone físico.

## Al integrar

No cambia las fuentes, sprites, mapas, colisiones, armas ni jugabilidad. Se ajustan 59 materiales existentes una vez; no añade luces, partículas, texturas, nodos, draw calls, pases de posprocesado ni lecturas de pantalla. Unas pocas operaciones aritméticas en shader ajustan la paleta, manteniendo el presupuesto de Arcade. El modo Historia usa el uniforme neutro y no ejecuta el ajuste de ambiente ni de enemigos. Reimportar shaders antes de exportar.

Segundo ajuste solicitado: la comparación de píxeles en Compatibility confirmó que incrementar Sprite3D.modulate por encima de 1 no aclara el color real. Se aplica una curva gamma 0,80 a los 279 recortes propios, sólo RGB, preservando alpha, tamaño y animación. Las hojas originales quedan intactas. Entorno, sombras, luces y efectos permanecen iguales. Ejecutar el script de aclarado sólo una vez sobre recortes de las hojas originales (no repetir sobre copias ya aclaradas).
