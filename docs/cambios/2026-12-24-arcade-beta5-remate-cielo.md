# Arcade beta 5 · remate y cielo infernal

## Qué cambia y por qué
- Remate más legible: indicador contextual Q/B sobre enemigos elegibles, cámara en tercera persona y congelación completa del mundo durante la secuencia nominal de 1,28 s. Solo avanza la presentación del remate; reloj de partida, oleadas, proyectiles y enemigos se reanudan al terminar.
- Sangre de impacto y partículas originales de demonios con vida corta y límites de instancias. Los efectos de remate no paralizan las partículas propias de la secuencia.
- Panorama infernal estático y dos capas de nubes/humo con parallax ligero. Se conserva la iluminación ambiental de calles y enemigos; sin parpadeos ni recálculo de radiancia por fotograma.
- Arbolado oscurecido para integrarse en la noche, caballos decorativos retirados solo en Arcade y proyectil de granada con ocho poses reales. Historia no se modifica.
- El machete sigue pendiente de una secuencia apropiada, no se confunden vistas de referencia con animación.

## Dónde está
Código y recursos en `noche/arcade`, integración en el juego y pruebas `tools/prueba_*.gd`.

## Cómo comprobarlo
`python3 tools/equipo.py pruebas`. Pruebas específicas de entrada real del remate, fragmentos, arbolado, granada y cielo. Comprobar también en el escenario real: indicador, congelación, continuidad de la partida, visibilidad de enemigos y panorama al girar.

## Al integrar
Conservar recursos originales y las reglas de jefes. No introducir modelos genéricos ni modificar la campaña. La primera presentación del remate puede sufrir una pausa de carga de GPU; la duración nominal no implica FPS sostenidos en todos los dispositivos.
