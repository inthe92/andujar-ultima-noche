# Ollerías: el cadáver de la pistola se reanima

**Fecha** · 2026-12-23
**Rama** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

Sustituye el primer encuentro anterior por el propio agente caído del hallazgo. Antes de coger la pistola permanece sentado en el suelo, apoyado contra el coche rojo de Ollerías, con las botas en el suelo y la cabeza vencida. Cadáver, arma y mancha se colocan junto al flanco real del vehículo; si este se mueve el hallazgo lo acompaña y busca una posición transitable. El rastro de sangre termina allí. El marcador del antiguo zombi remoto sigue deshabilitado. La recogida oculta el cadáver estático e instancia el mismo modelo, misma posición y orientación como enemigo. Levanta la cabeza, adelanta el torso y se incorpora en 2,85 segundos simulados; la fase no permite daño al jugador ni desplazamiento del infectado, pero sí que el jugador le dispare. Después usa la IA real de persecución y agresión del policía. No reaparece tras morir ni se duplica al cargar una partida. Se conservan el arma, sus siete balas, el aviso de farolas de Ollerías y la conversación con Inés.

## Dónde está

- `noche/historia.gd`, `noche/relato.gd`, `noche/suministros/Hallazgo.tscn`, `AgenteCaido.tscn`, `agente_caido.gd`.
- `noche/infectados/mordisco.gd`, `noche/infectados/reparto/personaje.gd`, `noche/partida.gd`.
- `noche/portada/archivo.gd`: puesto de cadáver 14, campo de fase opcional en guardado durante incorporación, acepta también filas de versiones anteriores.
- `tools/prueba_cadaver_reanimado.gd`, `tools/prueba_cadaver_guardado.gd`: continuidad, ataque, persistencia y disparo durante la incorporación. Se actualizan las pruebas antiguas que asumían el zombi remoto o el cuerpo tumbado.

## Cómo comprobarlo

Empezar Historia, seguir el rastro de sangre y observar al agente apoyado en la puerta. Recoger la pistola; tras cerrar el panel de recogida, el reloj de simulación continúa y el cadáver se incorpora. También se puede retroceder o disparar durante ese tiempo. Godot 4.7.2 macOS headless y Metal: posición y pose iniciales coinciden, vida del jugador se mantiene durante la incorporación y después el infectado le hace daño (100 → 88, 0 fallos). Guardado durante levantamiento y disparo tras cargar, 0 fallos. Parpadeo, cuerpos, marcadores, puestos de Historia, tamborilero y audio ambiental, 0 fallos. Recorrido completo Historia llega al embarque; persisten las dos aserciones anteriores sobre aparición ambiental y guardias sanitarios. Pendiente prueba física en Steam Deck.

## Al integrar

El cambio sustituye la decisión anterior de dejar el prólogo sin infectados: ahora existe un solo encuentro provocado por la propia recogida. No reactiva el marcador antiguo ni altera los puestos del testimonio. Mantener modificaciones de la música diegética y del mapa de ambos equipos. Inicio de equipo consultado; DNS remoto no disponible. Pendiente publicación.
