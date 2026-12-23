# Ecos de infectados al pasar por lugares de la ciudad

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La ciudad incorpora nueve zonas sonoras que, al cruzar el límite de una de ellas caminando, pueden reproducir un lamento, jadeo, ronquido o gruñido tras el jugador aunque no haya nadie. La fuente 3D queda inmóvil en coordenadas del mundo, a unos 3–6 m en un cono trasero y ligeramente a un lado; al girarse, el sonido viene del sitio donde surgió, no se mueve con el personaje. Se reutilizan cinco grabaciones de infectados, con tono y volumen variables, sin repetir la misma variante consecutivamente. La oclusión de esquinas o muros atenúa el sonido y sus agudos.

El sistema espera ocho segundos al arrancar una partida nueva, deja pasar 26–38 s entre ecos y consume cada punto una sola vez por sesión. Sólo se activa al entrar por movimiento, no por permanecer quieto, girarse, teletransportarse o reanudar dentro del área. No interfiere durante combate inmediato ni lectura. Está activo en Historia después de la fiesta inicial y antes de la señal de evacuación, o en Visita libre. Se detiene al pausar, abrir el inventario o entrar a San Miguel. Respeta el silencio, volumen general, menús y captura de imágenes. No se activa en red, PvP ni Travesía.

## Dónde está

- `noche/terror_psicologico.gd`: fuente AudioStreamPlayer3D local, selección del clip y tiempo de espera, filtro y oclusión.
- `noche/punto_terror.gd`: marcador con propiedades editables radio, volumen y habilitación.
- `noche/centro.tscn`: grupo **Centro/TerrorPsicologico** con nueve Marker3D. Ollerías (dos), Caldereros, Constitución (tres), Hoyo, Jardines y España.
- `noche/arena.gd`: preparación, avance y reinicio del efecto, y corte sonoro antes del interior de San Miguel.
- `tools/prueba_terror_psicologico.gd`: regresión con la escena real de Centro que se usa en Visita e Historia.

## Cómo comprobarlo

En Godot, abrir `noche/centro.tscn` y desplegar Centro → TerrorPsicologico para mover los puntos sobre calles y cambiar sus radios (3–3,5 m de inicio). Jugar desde Historia o Visita, esperar unos segundos tras empezar y cruzar el primer punto con auriculares. El sonido debería venir de atrás y quedar fijo al girarse; al dar vueltas en ese punto no debe repetirse. Los auriculares estéreo pueden localizar izquierda/derecha con mayor facilidad que delante/detrás: la fuente 3D sí queda geométricamente detrás.

Prueba efectuada en Godot 4.7.2 macOS:

```sh
godot --headless --path . --script res://tools/prueba_terror_psicologico.gd -- --visita --solo
godot --headless --path . --script res://tools/prueba_terror_psicologico.gd -- --historia --solo
```

Ambas rutas registran nueve puntos en calle transitable y **0 fallos**, usando el avance real de la arena. Se comprobó reproducción con bus Master, posición trasera fija al girar, clip distinto, cooldown, punto consumido, supresión por pausa/mapa/mute/cooperativo/iglesia/captura, vida y número de enemigos intactos y reinicio. El aviso del almacén de certificados del sistema macOS no afecta el resultado. En headless no se verifica la sensación subjetiva de profundidad o volumen en auriculares, pendiente de escucha en el dispositivo.

## Al integrar

El sistema no altera simulación, navegación, colisiones, enemigos, guardados ni controles. No consume el generador aleatorio de juego. Los puntos se almacenan en la escena y se leen directamente, por lo que conservan las ediciones del usuario. La memoria de punto gastado sólo vive en esa sesión; al comenzar otra partida se reinicia. Inicio de equipo consultado; sincronización remota pendiente por fallo de DNS de GitHub.
