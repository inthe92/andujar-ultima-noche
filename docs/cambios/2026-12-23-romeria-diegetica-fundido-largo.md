# Conservar la canción de romería y alargar su apagado

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La canción de romería se mantiene como sonido diegético en los altavoces de la celebración inicial, a petición expresa del usuario. La banda sonora de piano de fondo sigue desactivada. Esta corrección sustituye únicamente la retirada de la canción del cambio [audio solo ambiente](2026-12-23-audio-solo-ambiente.md).

Antes el apagado terminaba unos 5,1 segundos después del cambio de acto. Ahora hay tres breves caídas eléctricas menos agresivas y un fundido progresivo desde el segundo 5 hasta el 24. Además de reducir la potencia de la señal, se amortiguan los agudos de los altavoces de 2800 a 850 Hz. Si el jugador recoge la pistola o avanza rápidamente al siguiente acto, el reloj absoluto de Historia conserva la cola de la canción en vez de cortarla abruptamente. El tiempo no avanza durante pausa o lectura.

No se vuelve a iniciar la canción tras apagarse, ni al cargar una fase posterior: la restauración de Historia detiene el reproductor y sólo una pista ya viva puede completar su cola. Si se carga una partida todavía en el prólogo/acto de Voces antes de los 24 s, se recupera una posición aproximada en la canción según el reloj guardado. No se toca el progreso narrativo, el arma, las voces ni los sonidos ambientales.

## Dónde está

- `noche/ambiente/config_audio.gd`: `MUSICA=false` para la banda sonora, `ROMERIA=true` para el altavoz, parámetros `ROMERIA_FADE_DESDE` y `ROMERIA_FADE_HASTA`.
- `noche/relato.gd`, `actualizar_romeria`: controlador sonoro del altavoz, usa reloj de Historia y conserva su posición y oclusión.
- `tools/prueba_audio_ambiental.gd` y `tools/prueba_desarrollador.gd`: expectativas actualizadas.

## Cómo comprobarlo

Arrancar Historia desde portada: debe escucharse la música de la fiesta desde su altavoz. Atravesar la salida, recoger el arma y avanzar sin esperar: el sonido pierde potencia progresivamente durante unos 24 segundos de juego y no reaparece. Pausar a mitad de fundido y volver; no debe comenzar de nuevo. Cargar tras el apagado: sin canción. Visita y el resto de rutas conservan ambiente sin banda sonora.

Pruebas efectuadas en Godot 4.7.2 macOS:

```sh
godot --headless --path . --script res://tools/prueba_audio_ambiental.gd
godot --headless --path . --script res://tools/prueba_desarrollador.gd -- --historia --desarrollador
```

Portada real/Historia: **0 fallos**. Se verifica que las dos fuentes tienen políticas diferentes, que la canción está activa en el prólogo, baja de volumen a los 12 s, continúa al avanzar al acto 3, queda apagada a los 24 s, no reaparece, no arranca al cargar fases tardías y conserva la misma instancia de reproducción al pausar y volver. El fundido permanece fijo si no avanza el reloj. El test de desarrollador pasa 12 puntos de Historia en dos orientaciones, **0 fallos**.

El backend dummy headless no siempre informa de `stream_paused`; conserva instancia y ganancia durante la prueba, pero no verifica la pausa acústica real. Pendiente escuchar el cambio en altavoces y auriculares.

## Al integrar

Sin cambios en partidas guardadas, tiempos de simulación, hitos narrativos, IA ni controles. La configuración de ambas pistas se puede cambiar de manera independiente. Los archivos musicales siguen intactos.
