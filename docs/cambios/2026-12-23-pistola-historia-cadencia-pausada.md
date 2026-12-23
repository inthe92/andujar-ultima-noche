# Pistola de Historia: tiempo de recuperación entre disparos

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La pistola semiautomática del modo Historia ahora exige al menos 0,42 s de recuperación entre pulsaciones aceptadas (antes 0,1833 s). Aunque se pulse repetidamente, no dispara una ráfaga ni supera unas 2,38 pulsaciones aceptadas por segundo. El intervalo deja tiempo para que se asienten la pose, el retroceso visual y la deriva de apuntado. El destello y su duración no cambian. Tampoco se ralentizan Arcade/cooperativo ni la escopeta.

## Dónde está

- `noche/armas.gd`: `RATE_PISTOLA_HISTORIA`, `cadencia` y uso por `consume`. La secuencia de respaldo del atlas empieza inmediatamente y llega a reposo durante la espera extra; no modifica el nuevo modelo 3D ni la cámara.
- `tools/prueba_cadencia_historia.gd`: prueba sobre Centro de Historia, pulsación sostenida, ráfagas de teclas, comparación con Arcade y escopeta.

## Cómo comprobarlo

Empezar Historia, recoger la pistola y pulsar rápidamente el gatillo: los disparos deben quedar separados; mantenerlo sólo dispara una vez. Al cambiar a la escopeta se conserva su espera anterior.

Godot 4.7.2 macOS:

```sh
godot --headless --path . --script res://tools/prueba_cadencia_historia.gd -- --centro --solo --historia
godot --headless --path . --script res://tools/prueba_armas.gd
```

Regresión focal: **0 fallos**, siete disparos aceptados en 3 s, separación mínima real a 60 Hz 0,4333 s frente a 0,1833 s en Arcade y 0,70 s de escopeta. Se verifica la simulación del mapa y el fotograma de reposo antes del siguiente disparo. Regresión de armas preexistente: 0 fallos. Pendiente comprobar subjetivamente el ritmo con mando/Steam Deck.

## Al integrar

Sin cambios de cámara, modelos, guardados, daño, enemigos, escopeta, red ni otras armas. Los protagonistas con balas de reserva de Historia conservan la regla de semiautomático. Consulta de coordinación local realizada; DNS impidió sincronizar GitHub.
