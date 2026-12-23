# Dirección sonora sin música

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

> Actualización: la retirada de la canción de la romería se revierte selectivamente en [romería diegética y fundido largo](2026-12-23-romeria-diegetica-fundido-largo.md). El piano de fondo continúa desactivado.

## Qué cambia y por qué

Se retiran las dos fuentes musicales activas: la banda sonora de piano de fondo y la canción de romería de los altavoces del prólogo. Los reproductores dejan de iniciar las pistas y las detienen si se estaban reproduciendo. El apagón, el transcurso de la celebración y los efectos narrativos no dependen de que suene una canción.

Se conservan los recursos musicales originales para una futura decisión artística. Para reactivar la música, cambiar `MUSICA` a `true` en la configuración central; por defecto queda en `false`. El menú ya tenía exclusivamente aire, campana y paso; se mantienen tal cual. Las voces, sirenas, ambiente, impactos, pasos, puertas, fuego, retumbos y rotor conservan sus fuentes originales, así como el volumen general y el silencio de usuario. No se toca el bus Master para desactivar música.

## Dónde está

- `noche/ambiente/config_audio.gd`: interruptor de dirección sonora.
- `noche/noche.gd`, `update_music`: bloquear canción de fondo en todos los modos.
- `noche/relato.gd`, bloque de canción de celebración: impedir la reproducción sin alterar los otros efectos y la transición narrativa.
- `tools/prueba_audio_ambiental.gd`: comprobación desde entrada oficial (portada) y escenas de juego.
- Se actualizan las expectativas de música antigua en `tools/prueba_inventario.gd` y `tools/prueba_desarrollador.gd`.

## Cómo comprobarlo

Arrancar el juego desde su portada. Entrar en Historia y caminar durante la fiesta: el tema musical no debe sonar; los efectos y las voces siguen disponibles. Avanzar al resto de capítulos, visitar la ciudad o arrancar Travesía: no debe aparecer la antigua música de fondo. Al usar N, silencio global y vuelta al ambiente sin reaparecer la música.

Pruebas efectuadas en Godot 4.7.2 macOS:

```sh
godot --headless --path . --script res://tools/prueba_audio_ambiental.gd
godot --headless --path . --script res://tools/prueba_audio_ambiental.gd -- --visita --solo
godot --headless --path . --script res://tools/prueba_audio_ambiental.gd -- --prueba-travesia
godot --headless --path . --script res://tools/prueba_desarrollador.gd -- --historia --desarrollador
```

Resultados: portada real e Historia, Visita (desde entrada del proyecto) y escena de Travesía directa, **0 fallos** cada uno; 12 puntos de Historia del desarrollador en dos orientaciones, **0 fallos**. Se forzó el inicio de ambos reproductores musicales para comprobar que se detienen, no se silencia Master, se conserva efecto de paso y sus fuentes de ambiente, y se verifica N en modos sin portada. Godot macOS informa de certificados del sistema y recursos al finalizar headless, sin fallos de estas comprobaciones.

La actualización de la prueba de inventario no se ha ejecutado completa (requiere renderizado). Como son pruebas sin dispositivo de audio, queda pendiente comprobar el nivel subjetivo de los sonidos con auriculares.

## Al integrar

Cambio sólo sonoro; no altera guardados, navegación, combate, controles ni recursos de terceros. Conserva los archivos de música para restauración futura. Consulta de coordinación local realizada; DNS impidió sincronizar GitHub.
